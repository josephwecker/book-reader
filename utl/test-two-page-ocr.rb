#!/usr/bin/env ruby
# frozen_string_literal: true

require 'bundler/setup'
require 'rtesseract'
require 'mini_magick'
require 'fileutils'

# Test two-page OCR processing
if ARGV.empty?
  puts "Usage: #{$0} <image_file>"
  puts "\nThis script tests OCR on two-page spreads by:"
  puts "  1. Splitting the image in half (left/right pages)"
  puts "  2. Running OCR on each half separately"
  puts "  3. Comparing with full-image OCR"
  exit 1
end

image_path = ARGV[0]

unless File.exist?(image_path)
  puts "Error: File not found: #{image_path}"
  exit 1
end

puts "Testing two-page OCR on: #{image_path}"
puts "="*60

# Get image dimensions
img = MiniMagick::Image.open(image_path)
width = img.width
height = img.height
half_width = width / 2

puts "Image dimensions: #{width}x#{height}"
puts "Assuming two-page spread, each page: #{half_width}x#{height}"
puts "="*60

# Create temp files in current directory (RTesseract has issues with /tmp)
left_temp = "temp_left_#{Time.now.to_i}.png"
right_temp = "temp_right_#{Time.now.to_i}.png"

begin
  # Split the image
  puts "\nSplitting image..."
  system("magick '#{image_path}' -crop #{half_width}x#{height}+0+0 '#{left_temp}'")
  system("magick '#{image_path}' -crop #{half_width}x#{height}+#{half_width}+0 '#{right_temp}'")
  
  # Process left page
  puts "\nLeft page OCR:"
  start_time = Time.now
  left_text = RTesseract.new(left_temp, options: '--psm 6').to_s
  left_time = Time.now - start_time
  puts "  Time: #{left_time.round(2)}s"
  puts "  Characters: #{left_text.length}"
  puts "  First 100 chars: #{left_text[0..100].gsub(/\n/, ' ')}" if left_text.length > 0
  
  # Process right page
  puts "\nRight page OCR:"
  start_time = Time.now
  right_text = RTesseract.new(right_temp, options: '--psm 6').to_s
  right_time = Time.now - start_time
  puts "  Time: #{right_time.round(2)}s"
  puts "  Characters: #{right_text.length}"
  puts "  First 100 chars: #{right_text[0..100].gsub(/\n/, ' ')}" if right_text.length > 0
  
  # Process full image for comparison
  puts "\nFull image OCR (for comparison):"
  start_time = Time.now
  full_text = RTesseract.new(image_path, options: '--psm 6').to_s
  full_time = Time.now - start_time
  puts "  Time: #{full_time.round(2)}s"
  puts "  Characters: #{full_text.length}"
  
  # Summary
  puts "\n" + "="*60
  puts "SUMMARY:"
  puts "  Split processing: #{left_text.length + right_text.length} chars in #{(left_time + right_time).round(2)}s"
  puts "  Full processing:  #{full_text.length} chars in #{full_time.round(2)}s"
  puts "  Difference: #{(left_text.length + right_text.length) - full_text.length} chars"
  puts "  Time saved: #{(full_time - (left_time + right_time)).round(2)}s"
  
  # Save results
  output_base = image_path.sub(/\.\w+$/, '')
  File.write("#{output_base}_left.txt", left_text)
  File.write("#{output_base}_right.txt", right_text)
  File.write("#{output_base}_full.txt", full_text)
  puts "\nText saved to:"
  puts "  #{output_base}_left.txt"
  puts "  #{output_base}_right.txt"
  puts "  #{output_base}_full.txt"
  
ensure
  # Clean up temp files
  File.delete(left_temp) if File.exist?(left_temp)
  File.delete(right_temp) if File.exist?(right_temp)
end