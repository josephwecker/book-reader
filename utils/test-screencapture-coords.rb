#!/usr/bin/env ruby

# Test to see what coordinates screencapture -i returns

require 'tempfile'
require 'fileutils'

puts "Testing screencapture -i coordinate system"
puts "="*60
puts "\nWe'll take an interactive screenshot and examine the resulting image dimensions"
puts "This will tell us if screencapture uses display or mouse coordinates\n\n"

# Create a temporary file for the screenshot
tmpfile = Tempfile.new(['test_screenshot', '.png'])
tmppath = tmpfile.path
tmpfile.close

puts "Please select a region of the screen when the selection tool appears..."
puts "(Press ESC to cancel if needed)\n\n"

# Take interactive screenshot
success = system("screencapture -i '#{tmppath}'")

if success && File.exist?(tmppath) && File.size(tmppath) > 0
  # Get image dimensions using sips (built into macOS)
  dimensions = `sips -g pixelWidth -g pixelHeight '#{tmppath}' 2>/dev/null`
  
  if dimensions =~ /pixelWidth:\s*(\d+).*pixelHeight:\s*(\d+)/m
    width = $1.to_i
    height = $2.to_i
    
    puts "\nScreenshot dimensions: #{width}x#{height}"
    
    # Analyze what this tells us
    display_width = 3072
    display_height = 1920
    mouse_max_width = display_width / 2  # 1536
    mouse_max_height = display_height / 2  # 960
    
    puts "\nAnalysis:"
    puts "  Display resolution: #{display_width}x#{display_height}"
    puts "  Max mouse coords: #{mouse_max_width}x#{mouse_max_height}"
    
    if width > mouse_max_width || height > mouse_max_height
      puts "\n  → Screenshot size exceeds mouse coordinate limits"
      puts "  → This means screencapture uses DISPLAY resolution (2x on retina)"
    else
      puts "\n  → Screenshot size is within mouse coordinate limits"  
      puts "  → This could mean either:"
      puts "    1. You selected a small region, OR"
      puts "    2. screencapture uses mouse resolution"
    end
    
    puts "\nConclusion:"
    puts "  The screenshot has #{width}x#{height} actual pixels"
    puts "  This is what we'd pass to screencapture -R x,y,width,height"
  else
    puts "Could not determine image dimensions"
  end
  
  # Clean up
  File.delete(tmppath) if File.exist?(tmppath)
else
  puts "Screenshot was cancelled or failed"
end