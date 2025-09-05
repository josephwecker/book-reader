#!/usr/bin/env ruby

# Script to fix the over-aggressive typography markers and improper line breaks
# in the extracted markdown file

require 'fileutils'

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

def fix_markdown_file(input_file, output_file = nil)
  unless File.exist?(input_file)
    puts "Error: File '#{input_file}' not found"
    return false
  end
  
  output_file ||= input_file.sub(/\.md$/, '_fixed.md')
  
  puts "Processing: #{input_file}"
  puts "Output: #{output_file}"
  
  lines = File.readlines(input_file)
  
  fixed_content = []
  current_paragraph = []
  current_typography = nil
  in_header = true
  consecutive_empty = 0
  last_line_ended_sentence = false
  
  lines.each_with_index do |line, idx|
    line = line.strip
    
    # Preserve the header
    if in_header
      if line == '---'
        fixed_content << line
        fixed_content << ""
        in_header = false
      else
        fixed_content << line
      end
      next
    end
    
    # Check if it's a typography marker
    if line =~ /^%% f\(([\d.]+\|[\d.]+\|[\d.]+)\) %%$/
      new_typography = $1
      
      # Check if the size changed significantly (more than 5 points)
      should_add_marker = false
      if current_typography
        old_size = current_typography.split('|')[0].to_f
        new_size = new_typography.split('|')[0].to_f
        should_add_marker = (old_size - new_size).abs > 5.0
      else
        # First typography marker
        should_add_marker = true
        current_typography = new_typography
      end
      
      if should_add_marker
        # Save current paragraph if it exists
        unless current_paragraph.empty?
          paragraph_text = current_paragraph.join(' ').gsub(/\s+/, ' ').strip
          fixed_content << paragraph_text unless paragraph_text.empty?
          fixed_content << ""  # Empty line after paragraph
        end
        
        # Add the typography marker
        fixed_content << ""  # Empty line before marker
        fixed_content << "%% f(#{new_typography}) %%"
        fixed_content << ""  # Empty line after marker
        
        current_typography = new_typography
        current_paragraph = []
        consecutive_empty = 0
        last_line_ended_sentence = false
      else
        # Typography didn't change enough, but this might still indicate a paragraph break
        # if there was an empty line before it
        if consecutive_empty > 0 && !current_paragraph.empty?
          # There was an empty line, so treat as paragraph break
          paragraph_text = current_paragraph.join(' ').gsub(/\s+/, ' ').strip
          fixed_content << paragraph_text unless paragraph_text.empty?
          fixed_content << ""  # Add paragraph break
          current_paragraph = []
          last_line_ended_sentence = false
        end
      end
      consecutive_empty = 0
    elsif line.empty?
      consecutive_empty += 1
      # If we've seen 2+ empty lines, definitely a paragraph break
      if consecutive_empty >= 2 && !current_paragraph.empty?
        paragraph_text = current_paragraph.join(' ').gsub(/\s+/, ' ').strip
        fixed_content << paragraph_text unless paragraph_text.empty?
        fixed_content << ""  # Add paragraph break
        current_paragraph = []
        last_line_ended_sentence = false
      end
    elsif line.start_with?('#')
      # Preserve headers
      unless current_paragraph.empty?
        paragraph_text = current_paragraph.join(' ').gsub(/\s+/, ' ').strip
        fixed_content << paragraph_text unless paragraph_text.empty?
        current_paragraph = []
      end
      fixed_content << ""
      fixed_content << line
      fixed_content << ""
      consecutive_empty = 0
      last_line_ended_sentence = false
    else
      # Regular text
      # Check if this looks like the start of a new paragraph
      # (starts with capital letter or quote, and previous line ended a sentence)
      starts_new = line =~ /^[A-Z"'"\[]/ || line =~ /^—/
      
      # Check if previous text ended a sentence
      if !current_paragraph.empty?
        last_text = current_paragraph.last
        last_line_ended_sentence = last_text =~ /[.!?:]["']?$/ || last_text =~ /^—/
      end
      
      # If there was an empty line and this starts like a new paragraph, break
      if consecutive_empty > 0 && !current_paragraph.empty? && (starts_new || last_line_ended_sentence)
        paragraph_text = current_paragraph.join(' ').gsub(/\s+/, ' ').strip
        fixed_content << paragraph_text unless paragraph_text.empty?
        fixed_content << ""  # Add paragraph break
        current_paragraph = []
        last_line_ended_sentence = false
      end
      
      current_paragraph << line
      consecutive_empty = 0
    end
  end
  
  # Don't forget the last paragraph
  unless current_paragraph.empty?
    paragraph_text = current_paragraph.join(' ').gsub(/\s+/, ' ').strip
    fixed_content << paragraph_text unless paragraph_text.empty?
  end
  
  # Clean up multiple consecutive empty lines
  final_content = []
  prev_empty = false
  fixed_content.each do |line|
    if line.empty?
      unless prev_empty
        final_content << line
        prev_empty = true
      end
    else
      final_content << line
      prev_empty = false
    end
  end
  
  # Write the fixed content
  File.write(output_file, final_content.join("\n") + "\n")
  
  puts "\n✓ Fixed markdown saved to: #{output_file}"
  
  # Show statistics
  original_lines = lines.length
  fixed_lines = final_content.length
  original_markers = lines.count { |l| l.strip =~ /^%% f\(.*\) %%$/ }
  fixed_markers = final_content.count { |l| l.strip =~ /^%% f\(.*\) %%$/ }
  
  puts "\nStatistics:"
  puts "  Lines: #{original_lines} → #{fixed_lines}"
  puts "  Typography markers: #{original_markers} → #{fixed_markers}"
  puts "  Reduction: #{((1 - fixed_lines.to_f/original_lines) * 100).round(1)}% fewer lines"
  puts "  Marker reduction: #{((1 - fixed_markers.to_f/original_markers) * 100).round(1)}% fewer markers"
  
  # Show a sample
  puts "\nSample of fixed content:"
  puts "-" * 40
  # Find first content after header
  start_idx = final_content.index { |l| l =~ /^%% f\(.*\) %%$/ || (!l.empty? && !l.start_with?('#') && !l.start_with?('*') && !l.start_with?('---')) }
  if start_idx
    sample = final_content[start_idx, 15].join("\n")
    puts sample
  end
  puts "-" * 40
  
  true
end

# Main execution
if ARGV.empty?
  # Default to the problematic file
  input_file = "ebook_extract_20250905_133150.md"
else
  input_file = ARGV[0]
end

output_file = ARGV[1] if ARGV.length > 1

fix_markdown_file(input_file, output_file)