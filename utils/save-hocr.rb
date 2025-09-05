#!/usr/bin/env ruby
# frozen_string_literal: true

require 'fileutils'

# Save hOCR output for all debug images
debug_dirs = Dir.glob("debug_screenshots_*")

if debug_dirs.empty?
  puts "No debug screenshot directories found"
  exit 1
end

puts "Saving hOCR output for all debug images..."
puts "="*60

debug_dirs.each do |dir|
  puts "\nProcessing directory: #{dir}"
  
  # Create hocr subdirectory
  hocr_dir = File.join(dir, "hocr")
  FileUtils.mkdir_p(hocr_dir)
  
  # Find all PNG files
  images = Dir.glob(File.join(dir, "page_*.png")).sort
  
  images.each do |image_path|
    basename = File.basename(image_path, '.png')
    hocr_output_path = File.join(hocr_dir, "#{basename}.hocr")
    
    print "  Processing #{basename}... "
    
    # Generate hOCR using tesseract
    cmd = "tesseract '#{image_path}' '#{hocr_output_path.sub('.hocr', '')}' --psm 6 -c tessedit_create_hocr=1 2>/dev/null"
    
    if system(cmd)
      # Check file size
      if File.exist?(hocr_output_path)
        size = File.size(hocr_output_path)
        puts "✓ (#{(size / 1024.0).round(1)} KB)"
      else
        puts "✗ (file not created)"
      end
    else
      puts "✗ (tesseract failed)"
    end
  end
  
  # Create a summary file
  summary_path = File.join(hocr_dir, "summary.txt")
  File.open(summary_path, 'w') do |f|
    f.puts "hOCR Output Summary"
    f.puts "="*40
    f.puts "Generated: #{Time.now}"
    f.puts "Directory: #{dir}"
    f.puts "Images processed: #{images.length}"
    f.puts ""
    f.puts "Files:"
    Dir.glob(File.join(hocr_dir, "*.hocr")).sort.each do |hocr_file|
      size = File.size(hocr_file)
      f.puts "  #{File.basename(hocr_file)}: #{(size / 1024.0).round(1)} KB"
    end
  end
  
  puts "  Summary saved to: #{summary_path}"
end

puts "\n" + "="*60
puts "All hOCR files saved!"
puts "You can find them in the 'hocr' subdirectory of each debug folder."