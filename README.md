# Book Reader - Ebook OCR Automation Tool

An automated Ruby-based tool for extracting text from ebook reader applications using OCR (Optical Character Recognition) technology.

## Features

- **Automated Page Navigation**: Automatically navigates through ebook pages using keyboard shortcuts
- **OCR Text Extraction**: Uses Tesseract OCR to extract text from screenshots
- **Smart End Detection**: Detects when reaching the end of a document by comparing consecutive screenshots
- **Flexible Region Selection**: Interactive or manual coordinate selection for content areas
- **Markdown Output**: Saves extracted text as well-formatted markdown files
- **Formatting Preservation**: Optional hOCR mode to preserve document structure

## Prerequisites

### System Requirements
- **macOS** (required - uses native `screencapture` and AppleScript)
- **Ruby 3.4.5** (managed via RVM)
- **Tesseract OCR** (for text extraction)
- **ImageMagick** (for image comparison)

### Installation

1. **Install Homebrew dependencies:**
```bash
brew install tesseract
brew install imagemagick
```

2. **Install Ruby 3.4.5 with RVM:**
```bash
rvm install 3.4.5
rvm use 3.4.5
rvm gemset create book-reader
rvm gemset use book-reader
```

3. **Install Ruby gems:**
```bash
bundle install
```

Or manually:
```bash
gem install mini_magick
gem install rtesseract
```

## Usage

### Basic Usage

Run the automation script:
```bash
./read-a-book
```

Or:
```bash
ruby read-a-book
```

### Interactive Workflow

1. **Launch the script** - it will verify dependencies first
2. **Configure settings** when prompted:
   - Wait time between pages (default: 3.0 seconds)
   - Output filename (default: timestamped)
   - Formatting preservation option (y/N)
3. **Select content region**:
   - Method 1: Enter coordinates manually if known
   - Method 2: Use interactive mouse selection
4. **Switch to your ebook reader** within 5 seconds
5. **Let the automation run** - it will:
   - Capture screenshots of the content area
   - Navigate to the next page automatically
   - Extract text using OCR
   - Stop when detecting the end of document
6. **Find your extracted text** in the output markdown file

### Manual Stop
Press `Ctrl+C` at any time to stop early and save the extracted text.

## Configuration Options

### Command Line Options
- `--debug` - Enable debug mode with screenshot and hOCR file saving
- `--center` - Center the capture region both horizontally and vertically
- `--center-horizontal` - Center the capture region horizontally only
- `--center-vertical` - Center the capture region vertically only
- `--help` - Show help message

### Runtime Settings
| Option | Description | Default |
|--------|-------------|---------|
| `wait_time` | Delay after page navigation | 3.0 seconds |
| `output_file` | Custom output filename | Auto-generated timestamp |
| `preserve_formatting` | Use hOCR for structure preservation with typography tracking | false |
| `max_unchanged` | Number of unchanged screenshots before stopping | 2 |

## Display Resolution Detection

The script needs to know your display's UI resolution (not native pixel resolution) for proper coordinate handling and centering. It uses the following detection methods in order:

1. **Configuration file** (`.display_resolution`)
   - Create a file named `.display_resolution` in the project directory
   - Contents should be your UI resolution, e.g., `1792x1120`
   - This takes highest priority and overrides auto-detection

2. **System profiler "UI Looks like"**
   - Automatically reads from macOS system profiler when available
   - Not all systems report this field

3. **Native resolution mapping**
   - Detects common Mac displays and applies typical scaled resolutions:
     - MacBook Pro 14" (3072x1920) → 1792x1120 ("more space" setting)
     - MacBook Pro 16" (3456x2234) → 2016x1302 ("more space" setting)
     - MacBook Air 15" (3024x1964) → 1764x1145 ("more space" setting)
     - Other displays → assumes 2x scaling

4. **Fallback default**
   - Uses 1792x1120 if all detection methods fail
   - Displays a warning message with instructions to create config file

### Important Notes on Coordinates
- Mouse coordinates from `cliclick` are in UI/scaled resolution
- `screencapture -R` expects coordinates in UI/scaled resolution
- The captured images are saved at native pixel resolution (2x on retina)
- No coordinate scaling is needed between mouse input and screenshot capture

## OCR Capabilities

### Output Formats Supported
- **Plain Text**: Fast, basic text extraction
- **hOCR**: HTML format with positioning and confidence levels
- **TSV**: Tabular format with bounding boxes
- **ALTO XML**: Structured XML with layout analysis

### Page Segmentation Modes
- PSM 6: Uniform block of text (optimal for ebooks)
- PSM 3: Fully automatic page segmentation (default)
- PSM 11/12: Sparse text detection modes

## Technical Architecture

### Core Components

**EbookAutomator Class**
- `select_content_region`: Interactive or manual region selection
- `take_screenshot`: Captures screen regions using macOS `screencapture`
- `perform_ocr`: Uses RTesseract to extract text
- `navigate_next_page`: Sends keyboard events via AppleScript
- `images_are_similar?`: Detects document end by image comparison
- `save_extracted_text`: Outputs to markdown file

### Processing Workflow
1. User selects content region (interactive or manual)
2. Script captures screenshot of content area
3. Sends right arrow key to navigate next page
4. Performs OCR on captured screenshot
5. Compares consecutive screenshots to detect end
6. Saves all extracted text to markdown file

## Gem Documentation

### MiniMagick (v4.13.2)
- Provides Ruby interface to ImageMagick
- Used for image comparison to detect document end
- Keeps memory usage small by spawning command line programs
- [Documentation](https://github.com/minimagick/minimagick)

### RTesseract (v3.1.4)
- Ruby wrapper for Tesseract OCR
- Supports multiple output formats (text, PDF, TSV, hOCR)
- Configurable language and recognition options
- [Documentation](https://github.com/dannnylo/rtesseract)

## Troubleshooting

### Dependency Issues
- **screencapture not found**: This tool requires macOS
- **Tesseract not found**: Install with `brew install tesseract`
- **ImageMagick issues**: Ensure installed with `brew install imagemagick`

### OCR Quality
- Adjust `wait_time` if pages aren't fully loaded before capture
- Use PSM 6 for uniform text blocks (ebooks)
- Consider preprocessing options for low-quality images

### End Detection
- Increase `max_unchanged` if stopping too early
- Adjust similarity threshold in code if needed

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.