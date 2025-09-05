#!/usr/bin/env ruby

puts "Testing improved display resolution detection"
puts "="*60

# Test the actual detection logic
display_info = `system_profiler SPDisplaysDataType 2>/dev/null`

puts "Method 1: Check for .display_resolution file"
if File.exist?('.display_resolution')
  config = File.read('.display_resolution').strip
  puts "  Found config file: #{config}"
else
  puts "  No config file found"
end

puts "\nMethod 2: Check for 'UI Looks like' in system_profiler"
if display_info =~ /UI Looks like:\s*(\d+)\s*x\s*(\d+)/
  puts "  Found UI resolution: #{$1}x#{$2}"
else
  puts "  'UI Looks like' not found"
end

puts "\nMethod 3: Detect from native resolution"
if display_info =~ /Resolution:\s*(\d+)\s*x\s*(\d+)/
  native_w = $1.to_i
  native_h = $2.to_i
  puts "  Native resolution: #{native_w}x#{native_h}"
  
  case [native_w, native_h]
  when [3072, 1920]
    puts "  → MacBook Pro 14\" detected"
    puts "  → Using 'more space' setting: 1792x1120"
  when [3456, 2234]
    puts "  → MacBook Pro 16\" detected"
    puts "  → Using 'more space' setting: 2016x1302"
  when [3024, 1964]
    puts "  → MacBook Air 15\" detected"
    puts "  → Using 'more space' setting: 1764x1145"
  else
    puts "  → Unknown display, would use 2x scaling: #{native_w/2}x#{native_h/2}"
  end
else
  puts "  Could not detect native resolution"
end

puts "\n" + "="*60
puts "To override auto-detection, create a .display_resolution file:"
puts "  echo '1792x1120' > .display_resolution"