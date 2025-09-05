#!/usr/bin/env ruby

# Test the fixed centering logic
# Now all coordinates coming into apply_centering should already be in display resolution

def test_centering_fixed(desc, x, y, width, height, center_h, center_v)
  display_width = 3072
  display_height = 1920
  
  puts "\n#{desc}:"
  puts "  Input (display coords): [#{x}, #{y}, #{width}x#{height}]"
  
  # These are already display coordinates - no scaling needed
  actual_width = width
  actual_height = height
  original_x = x
  original_y = y
  
  # Calculate centered positions
  final_x = if center_h
    centered = (display_width - actual_width) / 2
    [centered, 0].max
  else
    original_x
  end
  
  final_y = if center_v
    centered = (display_height - actual_height) / 2
    [centered, 0].max
  else
    original_y
  end
  
  puts "  Centering: H=#{center_h}, V=#{center_v}"
  puts "  Result: [#{final_x}, #{final_y}, #{actual_width}x#{actual_height}]"
  
  if center_h
    puts "  H calc: (#{display_width} - #{actual_width}) / 2 = #{(display_width - actual_width) / 2}"
  end
  if center_v
    puts "  V calc: (#{display_height} - #{actual_height}) / 2 = #{(display_height - actual_height) / 2}"
  end
end

puts "Testing with coordinates that are already in display resolution:"
puts "="*60

# User's case - these are display coords from interactive selection
# (mouse coords would have been [79/2, 107/2, 802, 478] which got scaled to this)
test_centering_fixed("User's case (already display coords)", 158, 214, 1604, 956, true, false)

# Test normal centered case
test_centering_fixed("Normal centered case", 200, 200, 2000, 1200, true, true)

# Test edge case - full screen
test_centering_fixed("Full screen", 0, 0, 3072, 1920, true, true)

# Simulating what happens with interactive selection:
puts "\n" + "="*60
puts "SIMULATION: Interactive selection with mouse coords"
puts "="*60

mouse_x1, mouse_y1 = 79, 107
mouse_x2, mouse_y2 = 881, 585
mouse_width = mouse_x2 - mouse_x1  # 802
mouse_height = mouse_y2 - mouse_y1  # 478

puts "Mouse positions: [#{mouse_x1}, #{mouse_y1}] to [#{mouse_x2}, #{mouse_y2}]"
puts "Mouse dimensions: #{mouse_width}x#{mouse_height}"

# Convert to display coords (what interactive_region_selection does)
display_x = mouse_x1 * 2      # 158
display_y = mouse_y1 * 2      # 214
display_width = mouse_width * 2   # 1604
display_height = mouse_height * 2  # 956

puts "Display coords: [#{display_x}, #{display_y}, #{display_width}x#{display_height}]"
puts "These are what get passed to apply_centering"

test_centering_fixed("After conversion", display_x, display_y, display_width, display_height, true, false)