#!/usr/bin/env ruby

# Test the typography change detection logic

def significant_typography_change?(old_typo, new_typo)
  return false if old_typo.nil? || new_typo.nil?
  return false if old_typo == new_typo
  
  # Parse typography strings (format: "size|desc|asc")
  old_parts = old_typo.split('|').map(&:to_f)
  new_parts = new_typo.split('|').map(&:to_f)
  
  return false unless old_parts.length == 3 && new_parts.length == 3
  
  # Check if ALL three values changed
  size_changed = (old_parts[0] - new_parts[0]).abs > 0.01
  desc_changed = (old_parts[1] - new_parts[1]).abs > 0.01
  asc_changed = (old_parts[2] - new_parts[2]).abs > 0.01
  
  # All three must change
  return false unless size_changed && desc_changed && asc_changed
  
  # At least one must change by more than 1.0
  max_change = [
    (old_parts[0] - new_parts[0]).abs,
    (old_parts[1] - new_parts[1]).abs,
    (old_parts[2] - new_parts[2]).abs
  ].max
  
  max_change > 1.0
end

puts "Testing typography change detection"
puts "="*60

test_cases = [
  # [old, new, expected_result, description]
  ["30.0|7.5|7.5", "30.0|7.5|7.5", false, "Identical - no change"],
  ["30.0|7.5|7.5", "30.5|7.5|7.5", false, "Only size changed by 0.5"],
  ["30.0|7.5|7.5", "31.5|7.5|7.5", false, "Only size changed by 1.5"],
  ["30.0|7.5|7.5", "30.0|8.5|7.5", false, "Only descender changed"],
  ["30.0|7.5|7.5", "30.0|7.5|9.0", false, "Only ascender changed"],
  ["30.0|7.5|7.5", "31.5|8.0|7.5", false, "Two values changed, not all three"],
  ["30.0|7.5|7.5", "30.5|8.0|8.0", false, "All changed but max change is 0.5"],
  ["30.0|7.5|7.5", "31.0|8.5|8.5", false, "All changed, max change is exactly 1.0 (not > 1.0)"],
  ["30.0|7.5|7.5", "32.0|8.5|9.0", true, "All changed significantly"],
  ["24.0|6.0|6.0", "30.0|7.5|7.5", true, "Font size increase (all values changed)"],
  [nil, "30.0|7.5|7.5", false, "Old is nil"],
  ["30.0|7.5|7.5", nil, false, "New is nil"],
]

test_cases.each_with_index do |test_case, i|
  old_typo, new_typo, expected, description = test_case
  result = significant_typography_change?(old_typo, new_typo)
  status = result == expected ? "✓" : "✗"
  
  puts "\nTest #{i+1}: #{description}"
  puts "  Old: #{old_typo.inspect}"
  puts "  New: #{new_typo.inspect}"
  puts "  Expected: #{expected}, Got: #{result} #{status}"
  
  if result != expected
    puts "  ERROR: Test failed!"
    
    if old_typo && new_typo
      old_parts = old_typo.split('|').map(&:to_f)
      new_parts = new_typo.split('|').map(&:to_f)
      
      puts "  Changes:"
      puts "    Size: #{old_parts[0]} → #{new_parts[0]} (diff: #{(old_parts[0] - new_parts[0]).abs})"
      puts "    Desc: #{old_parts[1]} → #{new_parts[1]} (diff: #{(old_parts[1] - new_parts[1]).abs})"
      puts "    Asc:  #{old_parts[2]} → #{new_parts[2]} (diff: #{(old_parts[2] - new_parts[2]).abs})"
    end
  end
end

puts "\n" + "="*60
puts "Summary: Typography markers will only be inserted when:"
puts "1. ALL three values (size, descenders, ascenders) change"
puts "2. At least one value changes by more than 1.0"
puts "\nThis prevents excessive markers for minor variations."