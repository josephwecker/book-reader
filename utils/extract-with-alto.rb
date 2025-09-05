#!/usr/bin/env ruby

require 'rexml/document'
require 'tempfile'

# Extract text from image using ALTO format with smart typography markers
def extract_text_with_alto(image_path, debug: false)
  # Create temp file for ALTO output
  tmpfile = Tempfile.new(['ocr', '.xml'])
  output_base = tmpfile.path.sub('.xml', '')
  
  # Run tesseract with ALTO output
  system("tesseract '#{image_path}' '#{output_base}' --psm 1 alto 2>/dev/null")
  alto_path = "#{output_base}.xml"
  
  unless File.exist?(alto_path)
    puts "Error: Failed to generate ALTO output"
    return nil
  end
  
  # Parse ALTO XML
  alto_content = File.read(alto_path)
  doc = REXML::Document.new(alto_content)
  
  paragraphs = []
  last_avg_height = nil
  
  # Process each TextBlock (paragraph)
  doc.elements.each('//TextBlock') do |block|
    # Extract lines and calculate average text height
    lines = []
    heights = []
    
    block.elements.each('TextLine') do |line|
      line_text = []
      line.elements.each('String') do |string|
        line_text << string.attributes['CONTENT']
        # Use string height as typography indicator
        height = string.attributes['HEIGHT'].to_i
        heights << height if height > 0
      end
      lines << line_text.join(' ') unless line_text.empty?
    end
    
    next if lines.empty?
    
    # Calculate average height for this paragraph
    avg_height = heights.empty? ? 0 : (heights.sum.to_f / heights.count).round
    
    # Add typography marker if size changed significantly (> 20% change)
    if last_avg_height.nil? || (avg_height - last_avg_height).abs > (last_avg_height * 0.2)
      # Only add marker if there's a meaningful change
      if last_avg_height.nil? || (avg_height - last_avg_height).abs > 5
        paragraphs << "%% size: #{avg_height} %%"
        last_avg_height = avg_height
      end
    end
    
    # Add paragraph text (joining lines with spaces to preserve flow)
    paragraph_text = lines.join(' ')
    paragraphs << paragraph_text
    paragraphs << ""  # Empty line after paragraph
  end
  
  # Clean up temp file
  File.delete(alto_path) if File.exist?(alto_path)
  tmpfile.unlink
  
  # Remove trailing empty lines and return
  paragraphs.pop while paragraphs.last&.empty?
  paragraphs.join("\n")
end

# Test the function if run directly
if __FILE__ == $0
  test_image = ARGV[0] || Dir.glob("debug_screenshots_*/page_001.png").first
  
  unless test_image && File.exist?(test_image)
    puts "Usage: #{$0} <image_file>"
    puts "No image file specified and no test images found"
    exit 1
  end
  
  puts "Extracting text from: #{test_image}"
  puts "="*70
  
  result = extract_text_with_alto(test_image, debug: true)
  
  if result
    puts result
    
    # Show statistics
    lines = result.lines
    markers = lines.count { |l| l.strip.start_with?('%%') }
    paragraphs = result.split(/\n\n+/).reject(&:empty?)
    
    puts "\n" + "="*70
    puts "Statistics:"
    puts "  Typography markers: #{markers}"
    puts "  Paragraphs: #{paragraphs.count}"
    puts "  Total lines: #{lines.count}"
  else
    puts "Extraction failed"
  end
end