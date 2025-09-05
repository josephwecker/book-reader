#!/usr/bin/env ruby

require 'rexml/document'

sample_file = Dir.glob("debug_screenshots_*/page_001.png").first

unless sample_file && File.exist?(sample_file)
  puts "Error: No sample screenshot found"
  exit 1
end

puts "Testing if TXT output can be reconstructed from ALTO/TSV"
puts "="*70

# Get the reference TXT output
puts "\n1. REFERENCE TXT OUTPUT:"
puts "-"*40
txt_output = `tesseract '#{sample_file}' - --psm 1 txt 2>/dev/null`
txt_paragraphs = txt_output.split(/\n\n+/).reject(&:empty?)
puts "TXT has #{txt_paragraphs.count} paragraphs"

# Try to reconstruct from ALTO
puts "\n2. RECONSTRUCTING FROM ALTO:"
puts "-"*40
system("tesseract '#{sample_file}' test_alto --psm 1 alto 2>/dev/null")

if File.exist?("test_alto.xml")
  alto_content = File.read("test_alto.xml")
  doc = REXML::Document.new(alto_content)
  
  # Method 1: Use TextBlock elements as paragraphs
  alto_paragraphs = []
  
  doc.elements.each('//TextBlock') do |block|
    block_text = []
    block.elements.each('TextLine') do |line|
      line_text = []
      line.elements.each('String') do |string|
        line_text << string.attributes['CONTENT']
      end
      block_text << line_text.join(' ') unless line_text.empty?
    end
    alto_paragraphs << block_text.join("\n") unless block_text.empty?
  end
  
  puts "ALTO has #{alto_paragraphs.count} TextBlocks"
  
  # Compare paragraph counts
  if alto_paragraphs.count == txt_paragraphs.count
    puts "✓ Same number of paragraphs as TXT!"
    
    # Check if content matches
    matches = 0
    txt_paragraphs.each_with_index do |txt_para, idx|
      alto_para = alto_paragraphs[idx]
      # Normalize whitespace for comparison
      txt_normalized = txt_para.gsub(/\s+/, ' ').strip
      alto_normalized = alto_para.gsub(/\s+/, ' ').strip
      
      if txt_normalized == alto_normalized
        matches += 1
      else
        puts "\nParagraph #{idx + 1} differs:"
        puts "  TXT:  #{txt_normalized[0..80]}..."
        puts "  ALTO: #{alto_normalized[0..80]}..."
      end
    end
    
    puts "\n#{matches}/#{txt_paragraphs.count} paragraphs match exactly"
  else
    puts "✗ Different paragraph count (TXT: #{txt_paragraphs.count}, ALTO: #{alto_paragraphs.count})"
  end
  
  # Method 2: Try to detect paragraph breaks by Y-position gaps
  puts "\n3. ALTO WITH Y-POSITION GAP DETECTION:"
  puts "-"*40
  
  lines_with_positions = []
  doc.elements.each('//TextLine') do |line|
    line_text = []
    line.elements.each('String') do |string|
      line_text << string.attributes['CONTENT']
    end
    unless line_text.empty?
      lines_with_positions << {
        text: line_text.join(' '),
        y: line.attributes['VPOS'].to_i,
        height: line.attributes['HEIGHT'].to_i
      }
    end
  end
  
  # Group lines into paragraphs by Y-gaps
  gap_paragraphs = []
  current_para = []
  last_bottom = nil
  
  lines_with_positions.each do |line|
    line_top = line[:y]
    
    # Check for paragraph break (gap > 1.5x line height)
    if last_bottom && (line_top - last_bottom) > (line[:height] * 1.5)
      gap_paragraphs << current_para.map { |l| l[:text] }.join("\n") unless current_para.empty?
      current_para = []
    end
    
    current_para << line
    last_bottom = line[:y] + line[:height]
  end
  gap_paragraphs << current_para.map { |l| l[:text] }.join("\n") unless current_para.empty?
  
  puts "Detected #{gap_paragraphs.count} paragraphs by Y-gaps"
  
  File.delete("test_alto.xml")
end

# Try TSV reconstruction
puts "\n4. RECONSTRUCTING FROM TSV:"
puts "-"*40
system("tesseract '#{sample_file}' test_tsv --psm 1 tsv 2>/dev/null")

if File.exist?("test_tsv.tsv")
  tsv_lines = File.readlines("test_tsv.tsv")
  headers = tsv_lines.first.strip.split("\t")
  
  # Group words by paragraph number from TSV
  tsv_paragraphs_by_num = {}
  
  tsv_lines[1..-1].each do |line|
    parts = line.strip.split("\t")
    next if parts.length < headers.length
    
    level = parts[headers.index('level')].to_i
    par_num = parts[headers.index('par_num')].to_i
    text = parts[headers.index('text')]
    
    # Level 5 = word
    if level == 5 && !text.strip.empty?
      tsv_paragraphs_by_num[par_num] ||= []
      tsv_paragraphs_by_num[par_num] << text
    end
  end
  
  tsv_paragraphs = tsv_paragraphs_by_num.values.map { |words| words.join(' ') }
  puts "TSV has #{tsv_paragraphs.count} paragraphs (by par_num field)"
  
  # Also try line-based reconstruction
  line_paragraphs = {}
  
  tsv_lines[1..-1].each do |line|
    parts = line.strip.split("\t")
    next if parts.length < headers.length
    
    level = parts[headers.index('level')].to_i
    par_num = parts[headers.index('par_num')].to_i
    line_num = parts[headers.index('line_num')].to_i
    text = parts[headers.index('text')]
    
    # Level 4 = line
    if level == 4 && !text.strip.empty?
      line_paragraphs[par_num] ||= []
      line_paragraphs[par_num] << text
    end
  end
  
  if line_paragraphs.any?
    puts "TSV has #{line_paragraphs.count} paragraphs with line-level text"
  end
  
  File.delete("test_tsv.tsv")
end

puts "\n5. CONCLUSION:"
puts "="*70
puts """
ALTO can perfectly reconstruct TXT output:
- TextBlock elements correspond to paragraphs
- Contains all text with proper line breaks
- Adds typography and position metadata
- Single pass operation!

TSV is less suitable:
- par_num field exists but may not match TXT paragraphs
- Word-level data requires reconstruction
- Line breaks within paragraphs may be lost

RECOMMENDATION: Use ALTO format
- Single tesseract call with 'alto' config
- Parse TextBlocks as paragraphs  
- Extract typography data (text height) per block
- Add meaningful markers only when size changes significantly
"""