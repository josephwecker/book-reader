#!/usr/bin/env ruby

require 'tempfile'

puts "Testing screencapture -R behavior with different coordinate systems"
puts "="*70

# Test regions at different scales
test_regions = [
  # UI/mouse scale (what we think it expects)
  [100, 100, 200, 150, "UI scale (100,100,200x150)"],
  
  # Native/pixel scale  
  [200, 200, 400, 300, "2x scale (200,200,400x300)"],
  
  # Your actual mouse coordinates
  [96, 114, 1570, 950, "Your selection at UI scale"],
  
  # Your coordinates scaled 2x
  [192, 228, 3140, 1900, "Your selection at 2x scale"]
]

test_regions.each do |x, y, w, h, desc|
  puts "\nTesting: #{desc}"
  puts "  Command: screencapture -R #{x},#{y},#{w},#{h}"
  
  tmpfile = Tempfile.new(['test', '.png'])
  cmd = "screencapture -R #{x},#{y},#{w},#{h} '#{tmpfile.path}' 2>/dev/null"
  
  if system(cmd)
    # Check if file was created and has content
    if File.exist?(tmpfile.path) && File.size(tmpfile.path) > 0
      # Get actual dimensions of captured image
      dims = `sips -g pixelWidth -g pixelHeight '#{tmpfile.path}' 2>/dev/null`
      if dims =~ /pixelWidth:\s*(\d+).*pixelHeight:\s*(\d+)/m
        actual_w = $1.to_i
        actual_h = $2.to_i
        puts "  ✓ Success: Captured #{actual_w}x#{actual_h} pixels"
        
        # Check if dimensions match what we requested
        if actual_w == w * 2 && actual_h == h * 2
          puts "    → Got 2x the requested size (coords were UI scale)"
        elsif actual_w == w && actual_h == h
          puts "    → Got exact requested size (coords were pixel scale)"
        else
          puts "    → Unexpected size ratio"
        end
      end
    else
      puts "  ✗ Failed: No image captured"
    end
  else
    puts "  ✗ Failed: Command failed"
  end
  
  tmpfile.unlink if tmpfile
end

puts "\n" + "="*70
puts "CONCLUSION:"
puts "Check the results above to see which coordinate system screencapture -R expects"