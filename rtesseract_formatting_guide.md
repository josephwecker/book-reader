# RTesseract Formatting Detection Capabilities

## Output Formats

RTesseract can output several formats that preserve different levels of formatting:

### 1. **hOCR (HTML OCR)**
```ruby
hocr = RTesseract.new(image_path, output: 'hocr').to_s
```
- HTML format with CSS positioning
- Confidence levels for each word
- Hierarchical structure (pages → blocks → paragraphs → lines → words)
- Bounding boxes for all elements
- Can detect bold/italic through styling

### 2. **TSV (Tab-Separated Values)**
```ruby
tsv = RTesseract.new(image_path, output: 'tsv').to_s
```
- Tabular format with columns for:
  - Level (page/block/paragraph/line/word)
  - Page number, block number, paragraph number, etc.
  - Bounding box coordinates (left, top, width, height)
  - Confidence score
  - Text content

### 3. **ALTO XML**
```ruby
alto = RTesseract.new(image_path, output: 'alto').to_s
```
- Structured XML format
- Detailed layout analysis
- Font information where available

## Page Segmentation Modes (PSM)

Different PSM values affect how Tesseract interprets layout:

```ruby
# Common PSM options:
RTesseract.new(image_path, options: '--psm 0')  # Orientation and script detection
RTesseract.new(image_path, options: '--psm 1')  # Automatic page segmentation with OSD
RTesseract.new(image_path, options: '--psm 3')  # Fully automatic page segmentation (default)
RTesseract.new(image_path, options: '--psm 6')  # Uniform block of text (good for ebooks)
RTesseract.new(image_path, options: '--psm 11') # Sparse text, find as much text as possible
RTesseract.new(image_path, options: '--psm 12') # Sparse text with OSD
```

## Formatting Detection Examples

### Detect Text Blocks and Confidence
```ruby
tsv_output = RTesseract.new(image_path, output: 'tsv').to_s
lines = tsv_output.split("\n")[1..-1] # Skip header

lines.each do |line|
  level, page_num, block_num, par_num, line_num, word_num, 
  left, top, width, height, conf, text = line.split("\t")
  
  if conf.to_i > 80 && !text.strip.empty?
    puts "High confidence text: #{text} (#{conf}%)"
  end
end
```

### Extract Paragraph Structure
```ruby
hocr = RTesseract.new(image_path, output: 'hocr').to_s

# Parse paragraphs
paragraphs = hocr.scan(/<p class='ocr_par'[^>]*>(.*?)<\/p>/m)
paragraphs.each_with_index do |para, i|
  text = para.first.gsub(/<[^>]+>/, '').strip
  puts "Paragraph #{i+1}: #{text}" unless text.empty?
end
```

### Detect Headers (by position/size)
```ruby
tsv_output = RTesseract.new(image_path, output: 'tsv').to_s
words = []

tsv_output.split("\n")[1..-1].each do |line|
  data = line.split("\t")
  next if data[11].to_s.strip.empty?
  
  words << {
    text: data[11],
    top: data[7].to_i,
    height: data[9].to_i,
    confidence: data[10].to_i
  }
end

# Words at top of page with larger height might be headers
potential_headers = words.select { |w| w[:top] < 100 && w[:height] > 20 }
```

## Enhanced Script Options

The updated script now supports:

1. **Basic Mode**: Fast text extraction
2. **Formatting Mode**: Preserves structure using hOCR
3. **Two-page processing**: Automatically splits and processes left/right pages

You can extend the `extract_formatted_text_from_hocr` method to:
- Detect headers by position/font size
- Preserve italic/bold text
- Maintain paragraph breaks
- Identify code blocks by font family
- Extract footnotes by position

The hOCR format contains rich information about text positioning, font characteristics, and confidence levels that can be parsed to recreate document structure in markdown.
