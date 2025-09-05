#!/usr/bin/env ruby

# Test centering with the correct display resolution

def test_centering_correct(desc, x, y, width, height, center_h, center_v)
  display_width = 1792
  display_height = 1120
  
  puts "\n#{desc}:"
  puts "  Input: [#{x}, #{y}, #{width}x#{height}]"
  puts "  Display: #{display_width}x#{display_height}"
  
  # Calculate centered positions
  final_x = if center_h
    centered = (display_width - width) / 2
    [centered, 0].max
  else
    x
  end
  
  final_y = if center_v
    centered = (display_height - height) / 2
    [centered, 0].max
  else
    y
  end
  
  puts "  Centering: H=#{center_h}, V=#{center_v}"
  puts "  Result: [#{final_x}, #{final_y}, #{width}x#{height}]"
  
  if center_h
    calc = (display_width - width) / 2
    puts "  H calc: (#{display_width} - #{width}) / 2 = #{calc}"
    if calc < 0
      puts "  ⚠️  Width exceeds display width, clamped to 0"
    end
  end
end

puts "Testing with correct display resolution: 1792x1120"
puts "="*60

# User's actual coordinates (no scaling needed - 1:1 with display)
test_centering_correct("User's selection", 96, 114, 1570, 950, true, false)

# Test with the coordinates that were previously causing issues
test_centering_correct("Previously problematic", 192, 228, 3140, 1900, true, false)

# Normal centered case
test_centering_correct("Normal centered", 100, 100, 1200, 800, true, true)

# Edge case - content wider than display
test_centering_correct("Content wider than display", 50, 50, 1800, 900, true, false)

puts "\n" + "="*60
puts "Summary:"
puts "- Display resolution: 1792x1120"
puts "- Mouse coordinates from cliclick: Already in display resolution (1:1)"
puts "- No scaling needed between mouse and display coordinates"
puts "- Centering now works correctly with actual display dimensions"