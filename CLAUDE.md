# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
This is a Ruby-based ebook reader automation tool that captures screenshots from ebook reader applications, performs OCR text extraction, and compiles the text into markdown files. The project is designed for macOS and uses Tesseract for OCR processing.

## Development Commands

### Running the Main Script
```bash
./read-a-book                     # Run the main automation script (interactive)
ruby read-a-book                  # Alternative execution method
```

### Installing Dependencies
```bash
# Install system dependencies (macOS)
brew install tesseract            # OCR engine (required)
brew install imagemagick          # Image processing (required)

# Install Ruby gems via Bundler (preferred)
bundle install                    # Installs mini_magick and rtesseract from Gemfile

# Or install manually
gem install mini_magick          # ImageMagick Ruby interface (v4.13.2)
gem install rtesseract           # Tesseract Ruby wrapper (v3.1.4)
```

### Checking Dependencies
```bash
which tesseract                  # Verify Tesseract installation
which screencapture             # Verify screencapture (built into macOS)
ruby --version                   # Check Ruby version (3.4.5 currently in use)
```

## Code Architecture

### Main Components

**EbookAutomator Class (`read-a-book`)**
- Core automation engine that orchestrates the entire OCR workflow
- Key methods:
  - `select_content_region`: Interactive or manual region selection for screenshot area
  - `take_screenshot`: Captures screen regions using macOS `screencapture`
  - `perform_ocr`: Uses RTesseract to extract text from screenshots
  - `navigate_next_page`: Sends keyboard events via AppleScript
  - `images_are_similar?`: Detects when reaching end of document
  - `save_extracted_text`: Outputs extracted text to markdown file

### OCR Capabilities
The project uses Tesseract's ALTO XML format for optimal text extraction:
- **ALTO XML**: Primary format - preserves paragraph structure perfectly with typography metadata
- **Fallback**: Plain text extraction with PSM 1 (auto-OSD) if ALTO fails

Key features:
- PSM 1 (auto-OSD): Handles two-page spreads automatically
- Typography detection: Adds minimal markers only for significant size changes (>20% and >5 points)
- Single-pass operation: No need for multiple OCR calls
- Debug mode: Saves ALTO XML files for inspection

### Workflow
1. User selects content region (interactive or manual coordinates)
2. Script captures screenshot of content area
3. Sends right arrow key to navigate to next page
4. Performs OCR on captured screenshot
5. Compares consecutive screenshots to detect end of document
6. Saves all extracted text to markdown file

## Platform Requirements
- **macOS only**: Uses native `screencapture` command and AppleScript
- **Ruby 3.4.5**: Currently configured with RVM
- **Tesseract**: Required for OCR functionality
- **ImageMagick**: Required for image comparison

## Key Configuration Options
- `wait_time`: Delay after page navigation (default 3.0 seconds)
- `output_file`: Custom output filename (default: auto-generated timestamp)
- `preserve_formatting`: Option to use hOCR for structure preservation (parameter is accepted but feature not yet implemented)
- `max_unchanged`: Number of unchanged screenshots before stopping (default: 2)

## Gem Dependencies
- **mini_magick** (4.13.2): Provides ImageMagick interface for image comparison
- **rtesseract** (3.1.4): Ruby wrapper for Tesseract OCR with support for multiple output formats