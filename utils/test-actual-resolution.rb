#!/usr/bin/env ruby

# Test with the actual display resolution: 1792x1120

display_width = 1792
display_height = 1120

puts "Testing with actual display resolution: #{display_width}x#{display_height}"
puts "="*60

# User's reported mouse coordinates
mouse_x1, mouse_y1 = 96, 114
mouse_x2, mouse_y2 = 1666, 1064
mouse_width = mouse_x2 - mouse_x1  # 1570
mouse_height = mouse_y2 - mouse_y1  # 950

puts "\nMouse coordinates:"
puts "  Top-left: [#{mouse_x1}, #{mouse_y1}]"
puts "  Bottom-right: [#{mouse_x2}, #{mouse_y2}]"
puts "  Dimensions: #{mouse_width}x#{mouse_height}"

# Check if mouse coordinates match display resolution
puts "\nAnalysis:"
puts "  Max mouse X (1666) vs Display width (#{display_width}): #{mouse_x2 < display_width ? 'Within bounds' : 'Out of bounds'}"
puts "  Max mouse Y (1064) vs Display height (#{display_height}): #{mouse_y2 < display_height ? 'Within bounds' : 'Out of bounds'}"

# It looks like mouse coordinates are already in display resolution!
puts "\nConclusion:"
puts "  Mouse coordinates appear to already be in display resolution (1:1 scaling)"
puts "  No scaling needed - mouse coords = display coords"

# Test centering with correct resolution
puts "\n" + "-"*60
puts "Centering calculation with horizontal centering ON:"
centered_x = (display_width - mouse_width) / 2
centered_y = mouse_y1  # Keep original Y

puts "  Content width: #{mouse_width}"
puts "  Display width: #{display_width}"
puts "  Centered X: (#{display_width} - #{mouse_width}) / 2 = #{centered_x}"
puts "  Final region: [#{centered_x}, #{centered_y}, #{mouse_width}x#{mouse_height}]"

# This matches what you'd expect:
# (1792 - 1570) / 2 = 222 / 2 = 111