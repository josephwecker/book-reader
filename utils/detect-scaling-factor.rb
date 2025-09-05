#!/usr/bin/env ruby

require 'tempfile'

puts "Detecting the actual scaling factor between mouse and display coordinates"
puts "="*70
puts "\nThis will help determine the exact scaling ratio on your system."

# Method 1: Check system display information
puts "\n1. Checking system display configuration:"
puts "-" * 40

# Get display info using system_profiler
display_info = `system_profiler SPDisplaysDataType 2>/dev/null`
if display_info =~ /Resolution:\s*(\d+)\s*x\s*(\d+)/
  native_width = $1.to_i
  native_height = $2.to_i
  puts "   Native resolution: #{native_width}x#{native_height}"
  
  # Check for UI looks like info (Retina scaling)
  if display_info =~ /UI Looks like:\s*(\d+)\s*x\s*(\d+)/
    ui_width = $1.to_i
    ui_height = $2.to_i
    puts "   UI resolution: #{ui_width}x#{ui_height}"
    
    scale_x = native_width.to_f / ui_width
    scale_y = native_height.to_f / ui_height
    puts "   Calculated scale: #{scale_x}x (horizontal), #{scale_y}x (vertical)"
  end
end

# Method 2: Interactive test with screencapture
puts "\n2. Interactive test with screencapture:"
puts "-" * 40

# Check if cliclick is available
has_cliclick = system('which cliclick > /dev/null 2>&1')
unless has_cliclick
  puts "   ⚠️  cliclick not found. Install with: brew install cliclick"
  puts "   Skipping interactive test."
else
  puts "   Please position your mouse at a known location and press Enter..."
  puts "   (Try to position near the top-left corner of your screen)"
  gets
  
  mouse_pos = `cliclick p`.chomp
  if mouse_pos =~ /(\d+),(\d+)/
    mouse_x = $1.to_i
    mouse_y = $2.to_i
    puts "   Mouse position: [#{mouse_x}, #{mouse_y}]"
    
    # Take a small screenshot at that position using display coordinates
    # Try different scales to see which one works
    tmpfile = Tempfile.new(['scale_test', '.png'])
    
    [1.5, 2.0, 2.5, 3.0].each do |scale|
      display_x = (mouse_x * scale).to_i
      display_y = (mouse_y * scale).to_i
      
      # Try to capture a 100x100 region
      cmd = "screencapture -R #{display_x},#{display_y},100,100 '#{tmpfile.path}' 2>/dev/null"
      if system(cmd) && File.exist?(tmpfile.path) && File.size(tmpfile.path) > 0
        puts "   ✓ Scale #{scale}x works for coordinates"
        # Could analyze the image here if needed
      else
        puts "   ✗ Scale #{scale}x failed (out of bounds or error)"
      end
    end
    
    tmpfile.unlink
  end
end

# Method 3: Full screen analysis
puts "\n3. Full screen dimension analysis:"
puts "-" * 40

puts "   Taking a full screenshot to measure actual display dimensions..."
tmpfile = Tempfile.new(['fullscreen', '.png'])
if system("screencapture '#{tmpfile.path}' 2>/dev/null")
  dimensions = `sips -g pixelWidth -g pixelHeight '#{tmpfile.path}' 2>/dev/null`
  if dimensions =~ /pixelWidth:\s*(\d+).*pixelHeight:\s*(\d+)/m
    actual_width = $1.to_i
    actual_height = $2.to_i
    puts "   Full screenshot size: #{actual_width}x#{actual_height}"
    
    if has_cliclick
      # Get max mouse coordinates by moving to bottom-right
      # First move to a large coordinate to find the boundary
      `cliclick m:5000,5000`
      sleep 0.1
      max_mouse = `cliclick p`.chomp
      if max_mouse =~ /(\d+),(\d+)/
        max_mouse_x = $1.to_i
        max_mouse_y = $2.to_i
        puts "   Max mouse position: [#{max_mouse_x}, #{max_mouse_y}]"
        
        scale_x = actual_width.to_f / (max_mouse_x + 1)  # +1 because coords are 0-based
        scale_y = actual_height.to_f / (max_mouse_y + 1)
        
        puts "\n   DETECTED SCALING FACTOR:"
        puts "   Horizontal: #{scale_x.round(3)}x"
        puts "   Vertical: #{scale_y.round(3)}x"
        puts "   Average: #{((scale_x + scale_y) / 2).round(3)}x"
      end
    end
  end
  tmpfile.unlink
end

# Method 4: Analyze user's actual data
puts "\n4. Analysis of your reported coordinates:"
puts "-" * 40

# User's data
mouse_top_left = [96, 114]
mouse_bottom_right = [1666, 1064]
display_width = 3072
display_height = 1920

mouse_width = mouse_bottom_right[0] - mouse_top_left[0]  # 1570
mouse_height = mouse_bottom_right[1] - mouse_top_left[1]  # 950

puts "   Your mouse selection: [#{mouse_top_left.join(', ')}] to [#{mouse_bottom_right.join(', ')}]"
puts "   Selection size: #{mouse_width}x#{mouse_height}"
puts "   Display resolution: #{display_width}x#{display_height}"

# If we assume the selection should fit within the display
# The maximum scale would be:
max_scale_x = display_width.to_f / mouse_width
max_scale_y = display_height.to_f / mouse_height

puts "\n   Maximum possible scale (to fit in display):"
puts "   Horizontal: #{max_scale_x.round(3)}x (#{display_width}/#{mouse_width})"
puts "   Vertical: #{max_scale_y.round(3)}x (#{display_height}/#{mouse_height})"

# The actual scale is probably close to one of these common values
puts "\n   Likely scale factor: #{max_scale_x < 2.0 ? max_scale_x.round(3) : 2.0}x"

puts "\n" + "="*70
puts "RECOMMENDATION:"
puts "Based on your coordinates, the scale factor is likely around #{max_scale_x.round(2)}x"
puts "This is less than 2x, suggesting your display might be in a scaled resolution mode."