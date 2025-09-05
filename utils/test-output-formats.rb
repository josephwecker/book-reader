#!/usr/bin/env ruby

# Test different Tesseract output formats to see which preserves structure better

require 'fileutils'
require 'json'

# Find a sample screenshot to test
sample_file = Dir.glob("debug_screenshots_*/page_001.png").first || 
              Dir.glob("debug_screenshots_*/page_002.png").first

unless sample_file && File.exist?(sample_file)
  puts "Error: No sample screenshot found in debug_screenshots_* directories"
  exit 1
end

puts "Testing Tesseract output formats on: #{sample_file}"
puts "="*70

output_base = "test_output"

# Test different output formats
formats = {
  "txt" => "Plain text",
  "tsv" => "Tab-separated values with position data",
  "alto" => "ALTO XML format",
  "hocr" => "hOCR HTML format",
  "pdf" => "Searchable PDF"
}

formats.each do |format, description|
  puts "\n#{format.upcase}: #{description}"
  puts "-"*40
  
  # Clean up old files
  FileUtils.rm_f("#{output_base}.#{format}")
  FileUtils.rm_f("#{output_base}.xml") if format == "alto"
  
  # Run tesseract with the format
  cmd = "tesseract '#{sample_file}' #{output_base} --psm 1 #{format} 2>/dev/null"
  system(cmd)
  
  # Check what was created and show sample
  output_file = if format == "alto"
    "#{output_base}.xml"
  else
    "#{output_base}.#{format}"
  end
  
  if File.exist?(output_file)
    size = File.size(output_file)
    puts "✓ Created: #{output_file} (#{(size/1024.0).round(1)} KB)"
    
    # Show sample of output
    content = File.read(output_file)
    
    case format
    when "txt"
      lines = content.lines.take(10)
      puts "Sample (first 10 lines):"
      lines.each { |l| puts "  #{l.strip}" }
      
      # Check for paragraph structure
      paragraphs = content.split(/\n\n+/)
      puts "\nStructure: #{paragraphs.count} paragraphs detected"
      
    when "tsv"
      lines = content.lines.take(5)
      puts "Headers: #{lines.first.strip}"
      puts "Sample data rows:"
      lines[1..4].each { |l| 
        parts = l.strip.split("\t")
        if parts.length > 11
          puts "  Level #{parts[0]}: '#{parts[11]}' at (#{parts[6]},#{parts[7]})"
        end
      }
      
    when "alto", "hocr"
      # Look for text blocks/paragraphs
      if format == "alto"
        blocks = content.scan(/<TextBlock[^>]*>.*?<\/TextBlock>/m)
        puts "Structure: #{blocks.count} text blocks found"
        
        # Sample first block
        if blocks.first
          lines = blocks.first.scan(/<String[^>]*CONTENT="([^"]+)"/)
          if lines.any?
            puts "First block text:"
            text = lines.flatten.join(" ")
            puts "  #{text[0..200]}..." if text.length > 200
          end
        end
      else # hocr
        paragraphs = content.scan(/<p[^>]*class=['"]ocr_par['"][^>]*>.*?<\/p>/m)
        puts "Structure: #{paragraphs.count} paragraphs found"
        
        # Sample first paragraph
        if paragraphs.first
          text = paragraphs.first.gsub(/<[^>]+>/, ' ').gsub(/\s+/, ' ').strip
          puts "First paragraph:"
          puts "  #{text[0..200]}..." if text.length > 0
        end
      end
      
    when "pdf"
      puts "PDF created (binary format, not showing sample)"
    end
    
  else
    puts "✗ Failed to create output"
  end
end

# Clean up
FileUtils.rm_f(Dir.glob("#{output_base}.*"))

puts "\n" + "="*70
puts "RECOMMENDATION:"
puts "- TXT: Simple but preserves paragraph breaks with double newlines"
puts "- TSV: Has position data, could detect paragraph breaks by Y-gaps"
puts "- ALTO: XML with detailed structure and position data"
puts "- hOCR: HTML with structure, what we're currently using"
puts "- Consider using TSV or ALTO for better paragraph detection"