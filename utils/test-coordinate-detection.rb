#!/usr/bin/env ruby

# Test to understand the coordinate detection issue
# The problem: Mouse coordinates should be around [79, 107] but we're getting [79, 107, 1604x956]
# which suggests the width/height are already doubled

def analyze_coordinates(desc, x, y, width, height)
  display_width = 3072
  display_height = 1920
  
  puts "\n#{desc}:"
  puts "  Input: [#{x}, #{y}, #{width}x#{height}]"
  
  # What we expect from mouse coordinates on retina:
  # - Mouse coordinates are at half resolution
  # - So a full-screen selection would be ~1536x960 in mouse coords
  # - Which would become 3072x1920 when doubled for display
  
  mouse_max_width = display_width / 2  # 1536
  mouse_max_height = display_height / 2  # 960
  
  puts "  Expected max mouse coords: #{mouse_max_width}x#{mouse_max_height}"
  puts "  Actual display resolution: #{display_width}x#{display_height}"
  
  if width > mouse_max_width
    puts "  → Width #{width} > #{mouse_max_width}: Treating as DISPLAY coordinates"
    puts "  → This means NO scaling will be applied"
    puts "  → Problem: If these came from mouse detection, they're already scaled!"
  else
    puts "  → Width #{width} <= #{mouse_max_width}: Treating as MOUSE coordinates"
    puts "  → Will be scaled 2x to display coordinates"
  end
  
  # The issue seems to be:
  # 1. Mouse gives us coordinates like [79, 107]
  # 2. Interactive selection calculates width/height
  # 3. But the width/height might already be in display resolution
  
  puts "\n  If this is from interactive selection:"
  puts "    Start: [#{x}, #{y}]"
  puts "    End (implied): [#{x + width}, #{y + height}] = [#{x + width}, #{y + height}]"
  puts "    Width calculation: end_x - start_x = #{width}"
  puts "    Height calculation: end_y - start_y = #{height}"
end

# Test cases based on what the user is seeing
analyze_coordinates("User's actual case", 79, 107, 1604, 956)

# What we'd expect if mouse coordinates were properly at half resolution
analyze_coordinates("Expected mouse coords (half res)", 79, 107, 802, 478)

# What happens if the interactive selection is calculating in display coords
puts "\n" + "="*60
puts "HYPOTHESIS: Interactive selection might be calculating width/height in display coordinates"
puts "while the x,y positions are in mouse coordinates"
puts "="*60