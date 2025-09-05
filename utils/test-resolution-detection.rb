#!/usr/bin/env ruby

require 'tempfile'

puts "Testing display resolution auto-detection..."

tmpfile = Tempfile.new(['test', '.png'])
if system("screencapture '#{tmpfile.path}' 2>/dev/null")
  dims = `sips -g pixelWidth -g pixelHeight '#{tmpfile.path}' 2>/dev/null`
  tmpfile.unlink
  
  if dims =~ /pixelWidth:\s*(\d+).*pixelHeight:\s*(\d+)/m
    width = $1.to_i
    height = $2.to_i
    puts "Display resolution detected: #{width}x#{height}"
    
    if width == 1792 && height == 1120
      puts "✓ Matches expected resolution (1792x1120)"
    else
      puts "⚠️  Different from expected (1792x1120)"
    end
  else
    puts "Failed to parse dimensions"
  end
else
  puts "Failed to take screenshot"
end