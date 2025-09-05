#!/usr/bin/env ruby
# frozen_string_literal: true

require 'bundler/setup'
require 'rtesseract'
require 'mini_magick'

# Test OCR on a single image file
if ARGV.empty?
  puts "Usage: #{$0} <image_file> [psm_mode]"
  puts "\nPSM modes:"
  puts "  3 - Fully automatic page segmentation (default)"
  puts "  4 - Assume single column of text"
  puts "  6 - Uniform block of text"
  puts "  8 - Single word"
  puts "  11 - Sparse text"
  puts "  12 - Sparse text with OSD"
  exit 1
end

image_path = ARGV[0]
psm_mode = ARGV[1] || '6'

unless File.exist?(image_path)
  puts "Error: File not found: #{image_path}"
  exit 1
end

puts "Testing OCR on: #{image_path}"
puts "="*50

# Get image info
img = MiniMagick::Image.open(image_path)
puts "Image dimensions: #{img.width}x#{img.height}"
puts "Image format: #{img.type}"
puts "="*50

# Test different PSM modes
if psm_mode == 'all'
  puts "\nTesting all PSM modes:"
  [3, 4, 6, 8, 11, 12].each do |psm|
    puts "\nPSM #{psm}:"
    puts "-"*30
    begin
      text = RTesseract.new(image_path, options: "--psm #{psm}").to_s
      if text.strip.empty?
        puts "(No text detected)"
      else
        puts "Characters found: #{text.length}"
        puts "First 200 chars:"
        puts text[0..200]
      end
    rescue => e
      puts "Error: #{e.message}"
    end
  end
else
  # Test specific PSM mode
  puts "\nUsing PSM mode: #{psm_mode}"
  puts "-"*30
  
  begin
    start_time = Time.now
    text = RTesseract.new(image_path, options: "--psm #{psm_mode}").to_s
    duration = Time.now - start_time
    
    puts "OCR completed in #{duration.round(2)} seconds"
    puts "\nExtracted text (#{text.length} characters):"
    puts "="*50
    puts text
    puts "="*50
    
    # Save to file
    output_file = image_path.sub(/\.\w+$/, '_ocr.txt')
    File.write(output_file, text)
    puts "\nText saved to: #{output_file}"
    
  rescue => e
    puts "Error: #{e.message}"
    puts e.backtrace.first(5)
  end
end