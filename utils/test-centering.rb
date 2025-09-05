#!/usr/bin/env ruby

# Test the centering calculation logic with the user's specific case
# User reported: mouse [98, 108, 1595x965] resulted in negative x

def test_centering(x, y, width, height, center_horizontal, center_vertical)
  display_width = 3072
  display_height = 1920
  
  puts "\nTest case: [#{x}, #{y}, #{width}x#{height}]"
  puts "Center H: #{center_horizontal}, Center V: #{center_vertical}"
  puts "-" * 60
  
  # Check if we need to scale coordinates
  if width > display_width / 2
    # Coordinates appear to already be in display resolution
    actual_width = width
    actual_height = height
    original_x = x
    original_y = y
    coordinate_type = "display"
  else
    # Coordinates are in mouse resolution (half of display on retina)
    actual_width = width * 2
    actual_height = height * 2
    original_x = x * 2
    original_y = y * 2
    coordinate_type = "mouse (scaled to display)"
  end
  
  puts "Coordinate type: #{coordinate_type}"
  puts "Original position: [#{x}, #{y}]"
  puts "Scaled position: [#{original_x}, #{original_y}]"
  puts "Original size: #{width}x#{height}"
  puts "Scaled size: #{actual_width}x#{actual_height}"
  
  # Calculate positions based on centering options
  final_x = if center_horizontal
    centered = (display_width - actual_width) / 2
    puts "\nHorizontal centering calculation:"
    puts "  (#{display_width} - #{actual_width}) / 2 = #{centered}"
    # Don't allow negative values
    result = [centered, 0].max
    if centered < 0
      puts "  ⚠️  Negative value (#{centered}), clamping to 0"
    end
    result
  else
    original_x
  end
  
  final_y = if center_vertical
    centered = (display_height - actual_height) / 2
    puts "\nVertical centering calculation:"
    puts "  (#{display_height} - #{actual_height}) / 2 = #{centered}"
    # Don't allow negative values
    result = [centered, 0].max
    if centered < 0
      puts "  ⚠️  Negative value (#{centered}), clamping to 0"
    end
    result
  else
    original_y
  end
  
  puts "\nFinal result: [#{final_x}, #{final_y}, #{actual_width}x#{actual_height}]"
  
  if actual_width > display_width
    puts "⚠️  Warning: Width (#{actual_width}) exceeds display width (#{display_width})"
  end
  if actual_height > display_height
    puts "⚠️  Warning: Height (#{actual_height}) exceeds display height (#{display_height})"
  end
end

# Test the user's specific case
puts "Testing user's reported case:"
puts "=" * 60
test_centering(98, 108, 1595, 965, true, false)

# Test with different scenarios
puts "\n\nTesting additional scenarios:"
puts "=" * 60

# Normal case - should work fine
test_centering(100, 100, 800, 600, true, true)

# Edge case - exactly half display width
test_centering(100, 100, 1536, 960, true, true)

# Edge case - slightly over half display width (should be treated as display coords)
test_centering(100, 100, 1537, 960, true, true)