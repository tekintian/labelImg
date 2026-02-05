# labelImg - Image Annotation Tool
[中文版本 (Chinese Version)](README.md)
## Overview

labelImg is a graphical image annotation tool designed for computer vision tasks. It provides an intuitive interface for creating bounding box annotations on images, supporting multiple annotation formats such as Pascal VOC and YOLO.

## Features

- **User-Friendly Interface**: Clean, intuitive GUI built with PyQt
- **Multiple Annotation Formats**:
  - Pascal VOC XML format
  - YOLO format
- **Multi-language Support**: English, Simplified Chinese, Traditional Chinese
- **Customizable**: Adjust colors, labels, and drawing preferences
- **Keyboard Shortcuts**: Efficient workflow with keyboard commands
- **File Management**: Batch processing of images in directories

## Installation

### Prerequisites

- Python 3.x
- PyQt5 or PyQt4
- Required Python packages: `PyQt5`, `resources` (generated from resources.qrc)

### Installation Steps

1. **Clone the repository**:
   ```bash
   git clone https://github.com/tekintian/labelImg.git
   cd labelImg
   ```

2. **Install dependencies**:
   ```bash
   pip install PyQt5
   ```

3. **Generate resources file** (if needed):
   ```bash
   pyrcc5 -o resources.py resources.qrc
   ```

4. **Run the application**:
   ```bash
   python labelImg.py
   ```

## Usage Guide

### Basic Operations

1. **Open an Image**: Click "Open" or press `Ctrl+O` to open an image file
2. **Create Annotation**:
   - Select "Create RectBox" or press `W`
   - Draw a rectangle around the object
   - Enter the label for the object
3. **Save Annotation**: Click "Save" or press `Ctrl+S`
4. **Next/Previous Image**: Use `D` (next) and `A` (previous) to navigate through images

### Keyboard Shortcuts

- `Ctrl+O`: Open image
- `Ctrl+S`: Save annotation
- `W`: Create rectangle box
- `D`: Next image
- `A`: Previous image
- `Delete`: Delete selected annotation
- `Ctrl++`: Zoom in
- `Ctrl+-`: Zoom out
- `Ctrl+Q`: Quit

### Supported Annotation Formats

#### Pascal VOC XML Format
```xml
<annotation>
  <filename>image.jpg</filename>
  <object>
    <name>person</name>
    <bndbox>
      <xmin>100</xmin>
      <ymin>200</ymin>
      <xmax>300</xmax>
      <ymax>400</ymax>
    </bndbox>
  </object>
</annotation>
```

#### YOLO Format
```
0 0.5 0.5 0.4 0.3
```
- Class ID, x_center, y_center, width, height (normalized coordinates)

## Project Structure

```
labelImg/
├── labelImg.py              # Main application entry point
├── resources.py             # Compiled resources (generated from resources.qrc)
├── resources.qrc            # Qt resource file
├── setup.py                 # Installation setup
├── libs/                    # Core libraries
│   ├── canvas.py            # Drawing canvas
│   ├── labelFile.py         # Annotation file handling
│   ├── shape.py             # Shape definitions
│   ├── pascal_voc_io.py     # Pascal VOC format support
│   ├── yolo_io.py           # YOLO format support
│   ├── stringBundle.py      # Internationalization
│   ├── settings.py          # Application settings
│   └── ...                  # Other UI components
├── resources/               # Resources directory
│   ├── icons/               # Application icons
│   └── strings/             # Translation files
└── tests/                   # Test files
```

## Customization

### Adding Custom Labels

1. Edit the `data/predefined_classes.txt` file
2. Add your custom labels, one per line
3. Restart the application

### Changing Colors

1. Click "View" → "Box Line Color"
2. Select your preferred color
3. The new color will be applied to all new annotations

### Language Settings

1. Click "Language" in the menu
2. Select your preferred language (English, Simplified Chinese, Traditional Chinese)
3. Restart the application for changes to take effect

## Troubleshooting

### Common Issues

1. **Missing string resources**: Ensure the `resources.py` file is properly generated from `resources.qrc`
2. **PyQt import errors**: Make sure you have installed the correct version of PyQt (PyQt5 is recommended)
3. **Annotation format issues**: Check that you're using the correct format for your use case

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/your-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin feature/your-feature`)
5. Create a new Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

This project is an upgraded version of [HumanSignal/labelImg](https://github.com/HumanSignal/labelImg). We would like to express our sincere gratitude to the original author and contributors for their foundational work. Since the original project had become outdated and was no longer maintained, we decided to create this updated version to continue supporting the community.

- Based on the original labelImg tool by tzutalin and HumanSignal
- Thanks to all contributors for their valuable work
- Icons provided by various open-source icon sets

## Contact

For issues, questions, or suggestions, please open an issue on the GitHub repository.

---

**Happy annotating!** 🎯
This is a comprehensive guide to using labelImg, a powerful image annotation tool for computer vision tasks. It covers installation, usage, customization, and troubleshooting.