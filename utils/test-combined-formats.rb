#!/usr/bin/env ruby

require 'rexml/document'
require 'fileutils'

# Find a sample screenshot
sample_file = Dir.glob("debug_screenshots_*/page_001.png").first

unless sample_file && File.exist?(sample_file)
  puts "Error: No sample screenshot found"
  exit 1
end

puts "Testing combined OCR approach with: #{sample_file}"
puts "="*70

# Step 1: Get plain text with good paragraph detection
puts "\n1. PLAIN TEXT OUTPUT (for paragraph structure):"
puts "-"*40

txt_output = `tesseract '#{sample_file}' - --psm 1 txt 2>/dev/null`
paragraphs = txt_output.split(/\n\n+/).reject(&:empty?)

puts "Found #{paragraphs.count} paragraphs"
puts "\nFirst 3 paragraphs:"
paragraphs[0..2].each_with_index do |para, idx|
  puts "\n[Paragraph #{idx + 1}]"
  puts para[0..200] + (para.length > 200 ? "..." : "")
end

# Step 2: Get ALTO XML for detailed typography/position data
puts "\n\n2. ALTO XML OUTPUT (for typography and position):"
puts "-"*40

# Generate ALTO
system("tesseract '#{sample_file}' test_alto --psm 1 alto 2>/dev/null")

if File.exist?("test_alto.xml")
  alto_content = File.read("test_alto.xml")
  doc = REXML::Document.new(alto_content)
  
  # Extract text blocks with their styling info
  text_blocks = []
  
  doc.elements.each('//TextBlock') do |block|
    block_data = {
      id: block.attributes['ID'],
      x: block.attributes['HPOS'].to_i,
      y: block.attributes['VPOS'].to_i,
      width: block.attributes['WIDTH'].to_i,
      height: block.attributes['HEIGHT'].to_i,
      lines: []
    }
    
    block.elements.each('TextLine') do |line|
      line_data = {
        y: line.attributes['VPOS'].to_i,
        height: line.attributes['HEIGHT'].to_i,
        baseline: line.attributes['BASELINE'].to_i,
        strings: []
      }
      
      line.elements.each('String') do |string|
        line_data[:strings] << {
          text: string.attributes['CONTENT'],
          font_size: string.attributes['FONTSIZE']&.to_f,
          x: string.attributes['HPOS'].to_i,
          width: string.attributes['WIDTH'].to_i,
          height: string.attributes['HEIGHT'].to_i
        }
      end
      
      block_data[:lines] << line_data unless line_data[:strings].empty?
    end
    
    text_blocks << block_data unless block_data[:lines].empty?
  end
  
  puts "Found #{text_blocks.count} text blocks in ALTO"
  
  # Analyze font sizes across blocks
  font_sizes = []
  text_blocks.each do |block|
    block[:lines].each do |line|
      line[:strings].each do |str|
        font_sizes << str[:font_size] if str[:font_size]
      end
    end
  end
  
  if font_sizes.any?
    puts "Font size range: #{font_sizes.min} - #{font_sizes.max}"
    puts "Unique font sizes: #{font_sizes.uniq.sort.join(', ')}"
  end
  
  # Show first block's details
  if text_blocks.first
    first_block = text_blocks.first
    puts "\nFirst text block details:"
    puts "  Position: (#{first_block[:x]}, #{first_block[:y]})"
    puts "  Size: #{first_block[:width]}x#{first_block[:height]}"
    puts "  Lines: #{first_block[:lines].count}"
    
    # Get text and average font size
    texts = []
    sizes = []
    first_block[:lines].each do |line|
      line[:strings].each do |str|
        texts << str[:text]
        sizes << str[:height]  # Use height as proxy for size
      end
    end
    avg_height = sizes.empty? ? 0 : (sizes.sum.to_f / sizes.count).round(1)
    
    puts "  Average text height: #{avg_height}"
    puts "  Text: #{texts.join(' ')[0..150]}..."
  end
  
  FileUtils.rm_f("test_alto.xml")
end

# Step 3: Get TSV for word-level position data
puts "\n\n3. TSV OUTPUT (for word positions and confidence):"
puts "-"*40

# Generate TSV
system("tesseract '#{sample_file}' test_tsv --psm 1 tsv 2>/dev/null")

if File.exist?("test_tsv.tsv")
  tsv_content = File.read("test_tsv.tsv")
  lines = tsv_content.lines
  headers = lines.first.strip.split("\t")
  
  # Parse TSV data
  tsv_data = []
  lines[1..-1].each do |line|
    parts = line.strip.split("\t")
    next if parts.length < headers.length
    
    row = {}
    headers.each_with_index { |h, i| row[h] = parts[i] }
    tsv_data << row
  end
  
  # Analyze paragraph breaks by Y-position gaps
  paragraphs_by_gap = []
  current_para = []
  last_y = nil
  
  tsv_data.select { |r| r['level'] == '5' && !r['text'].strip.empty? }.each do |word|
    y_pos = word['top'].to_i
    
    if last_y && (y_pos - last_y).abs > 50  # Gap threshold
      paragraphs_by_gap << current_para unless current_para.empty?
      current_para = []
    end
    
    current_para << word['text']
    last_y = y_pos + word['height'].to_i
  end
  paragraphs_by_gap << current_para unless current_para.empty?
  
  puts "Detected #{paragraphs_by_gap.count} paragraphs by Y-position gaps"
  
  # Analyze confidence scores
  confidences = tsv_data.select { |r| r['level'] == '5' }.map { |r| r['conf'].to_i }
  if confidences.any?
    avg_conf = (confidences.sum.to_f / confidences.count).round(1)
    puts "Average word confidence: #{avg_conf}%"
    puts "Confidence range: #{confidences.min}% - #{confidences.max}%"
  end
  
  FileUtils.rm_f("test_tsv.tsv")
end

# Step 4: Propose combined approach
puts "\n\n4. PROPOSED COMBINED APPROACH:"
puts "="*70

puts """
1. Use TXT format for primary text extraction and paragraph detection
   - Best paragraph break detection
   - Clean text without markup
   
2. Use ALTO XML for typography metadata
   - Extract average text height per paragraph
   - Detect headers by significant size changes
   - Get position data for layout analysis
   
3. Combine them:
   - For each TXT paragraph, find corresponding ALTO TextBlock
   - Calculate average text height/size for the paragraph
   - Add typography marker only when size changes significantly
   - Preserve TXT's paragraph breaks

Example output:
--------------
%% size: 48 %%
CHAPTER 2

%% size: 32 %%  
MEASURING PERFORMANCE

%% size: 24 %%
Here are many frameworks and methodologies that aim to improve the way we build
software products and services. We wanted to discover what works and what doesn't in a
scientific way...

This gives us:
- Clean, readable text (from TXT)
- Accurate paragraph breaks (from TXT)
- Typography metadata (from ALTO)
- Minimal, meaningful markers
"""

FileUtils.rm_f("test_alto.xml", "test_tsv.tsv")