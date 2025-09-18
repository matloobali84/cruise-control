# 🖥️ Cruise Control - Desktop Control App

Control your desktop mouse and keyboard from your mobile device using WiFi connection. No desktop app installation required - just open a web browser!

## ✨ Features

- **Mouse Control**: Touch and drag to move mouse, tap to click
- **Keyboard Control**: Virtual keyboard with special keys
- **WiFi Connection**: Connect via same WiFi network
- **No Desktop App**: Just open browser on desktop
- **Cross-Platform**: Works on Windows, Mac, and Linux

## 🚀 Quick Start

### Step 1: Desktop Setup
1. Open terminal/command prompt on your desktop
2. Navigate to the project folder
3. Run the Python server:
   ```bash
   python desktop_server.py
   ```
4. Browser will open automatically at `http://localhost:3000`
5. Note the IP address shown in terminal

### Step 2: Mobile Setup
1. Install Flutter dependencies:
   ```bash
   flutter pub get
   ```
2. Run the mobile app:
   ```bash
   flutter run
   ```
3. Enter the desktop IP address in the mobile app
4. Click "Connect" and start controlling!

## 📱 How to Use

### Mouse Control
- **Move**: Touch and drag on the control area
- **Left Click**: Tap on the control area
- **Right Click**: Long press on the control area
- **Scroll**: Vertical drag on the control area

### Keyboard Control
- Use the quick keys for common functions
- Ctrl, Alt, Shift, Tab, Enter, Space, Esc, Delete
- Arrow keys for navigation

## 🔧 Technical Details

### Mobile App (Flutter)
- **Connection Screen**: Enter desktop IP and connect
- **Control Screen**: Mouse and keyboard control interface
- **HTTP Communication**: Sends commands to desktop server

### Desktop Server (Python)
- **Web Server**: Serves control page and receives commands
- **Mouse Control**: Uses `pynput` library for mouse simulation
- **Keyboard Control**: Uses `pynput` library for keyboard simulation
- **Auto-Install**: Automatically installs required packages

## 📋 Requirements

### Desktop
- Python 3.6+
- Internet connection
- Web browser

### Mobile
- Flutter SDK
- Android/iOS device
- Same WiFi network as desktop

## 🛠️ Installation

### Desktop Server
```bash
# Install Python dependencies
pip install pynput

# Run the server
python desktop_server.py
```

### Mobile App
```bash
# Install Flutter dependencies
flutter pub get

# Run on device/emulator
flutter run
```

## 🔒 Security Notes

- Only works on same WiFi network
- No external internet connection required
- Commands are sent locally
- No data is stored or transmitted externally

## 🐛 Troubleshooting

### Connection Issues
- Make sure both devices are on same WiFi
- Check firewall settings
- Verify IP address is correct
- Try different port if 3000 is busy

### Control Issues
- Grant necessary permissions to Python script
- Check if antivirus is blocking the connection
- Restart both mobile app and desktop server

## 📄 License

This project is for educational purposes. Use responsibly and only on devices you own.

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

---

**Enjoy controlling your desktop from your mobile! 🎮📱** 