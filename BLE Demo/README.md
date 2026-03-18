# BLE Demo - Bluetooth Low Energy Communication App

A SwiftUI-based iOS application demonstrating Bluetooth Low Energy (BLE) communication between Apple devices using CoreBluetooth framework.

## Features

- ✅ Scan and discover nearby BLE devices
- ✅ Display device name and UUID
- ✅ Connect to selected BLE device
- ✅ Real-time connection status updates
- ✅ Send data to connected device
- ✅ Receive acknowledgement from device
- ✅ Display responses from peripheral
- ✅ Disconnect functionality
- ✅ Comprehensive error handling
- ✅ Clean MVVM architecture

## Architecture

The project follows MVVM (Model-View-ViewModel) pattern:

```
BLE Demo/
├── App/
│   └── BLE_DemoApp.swift          # App entry point
├── Views/
│   ├── DeviceListView.swift       # Main UI with scan/connect
│   └── DeviceRowView.swift        # Individual device row
├── ViewModel/
│   └── BLEViewModel.swift         # Business logic layer
├── Services/
│   └── BLEManager.swift           # CoreBluetooth manager
└── Model/
    ├── BLEDevice.swift            # Device model
    └── BLEConnectionState.swift   # Connection state enum
```

## Requirements

- iOS 14.0+
- Xcode 13.0+
- Swift 5.5+
- Physical iOS device (BLE doesn't work in simulator)
- Bluetooth permissions configured

## Setup & Installation

1. Clone or download the project
2. Open `BLE Demo.xcodeproj` in Xcode
3. Connect your iPhone via USB
4. Select your device as the build target
5. Build and run (⌘R)

## Bluetooth Permissions

The app requires Bluetooth permissions. These are already configured in the project:

- `NSBluetoothAlwaysUsageDescription`: "This app uses Bluetooth to connect to nearby devices."
- `NSBluetoothPeripheralUsageDescription`: "This app uses Bluetooth to connect to nearby devices."

## How to Use

### As Central Device (Scanner)

1. Launch the app on your iPhone
2. Tap "Scan for Devices" button
3. Wait for nearby BLE devices to appear in the list
4. Tap "Connect" on the device you want to connect to
5. Once connected, tap "Send 'Hello Device'" to send data
6. View the acknowledgement status below the send button
7. Any response from the peripheral will appear in the "Response from Device" section
8. Tap "Disconnect" to end the connection

### Testing Between Two Devices

To test the full communication flow, you need:
- One device running this app (Central/Scanner)
- Another device acting as BLE Peripheral

#### Option 1: Use a BLE Peripheral App
Download a BLE peripheral simulator app like:
- LightBlue Explorer (iOS)
- nRF Connect (iOS/Android)

#### Option 2: Create a macOS Peripheral App
A companion macOS app can be created to act as a BLE peripheral that:
- Advertises a BLE service
- Receives "Hello Device" message
- Sends back an acknowledgement

## BLE Communication Flow

### 1. Initialization
```
App Launch → BLEManager Init → CBCentralManager Init
```

### 2. Scanning
```
User Taps Scan → Check Bluetooth State → Start Scanning
→ Discover Peripherals → Display in List
```

### 3. Connection
```
User Taps Connect → Stop Scanning → Connect to Peripheral
→ Discover Services → Discover Characteristics
→ Subscribe to Notifications
```

### 4. Data Transfer
```
User Taps Send → Find Writable Characteristic
→ Write "Hello Device" → Receive Write Acknowledgement
→ (Optional) Receive Response via Notification
```

### 5. Disconnection
```
User Taps Disconnect → Cancel Connection
→ Update UI State → Clear Data
```

## Technical Implementation

### CoreBluetooth Roles

**Central (This App)**
- Scans for peripherals
- Initiates connections
- Reads/writes characteristics
- Receives notifications

**Peripheral (Target Device)**
- Advertises services
- Accepts connections
- Provides characteristics
- Sends notifications

### Key Components

#### BLEManager
- Manages CBCentralManager
- Handles device discovery
- Manages connections
- Performs read/write operations
- Publishes state changes

#### BLEViewModel
- Bridges UI and BLE logic
- Exposes observable properties
- Provides user actions
- Handles state management

#### DeviceListView
- Displays connection status
- Shows device list
- Provides scan controls
- Shows connected device UI
- Displays acknowledgements

## Connection States

- **Idle**: Ready to scan
- **Scanning**: Actively searching for devices
- **Connecting**: Attempting connection
- **Connected**: Successfully connected
- **Disconnected**: Connection ended
- **Error**: Bluetooth issue (off, unauthorized, etc.)

## Error Handling

The app handles various error scenarios:
- Bluetooth powered off
- Bluetooth unauthorized
- Connection failures
- Service discovery errors
- Characteristic write failures
- Disconnection errors

## Troubleshooting

### No devices appear when scanning
- Ensure Bluetooth is enabled on both devices
- Check that the peripheral is advertising
- Verify Bluetooth permissions are granted
- Try restarting Bluetooth

### Cannot connect to device
- Device may not accept connections
- Device may already be connected to another central
- Try scanning again

### Send button doesn't work
- Device may not have writable characteristics
- Check console logs for detailed error messages

### No acknowledgement received
- Device may not support write with response
- Check if characteristic supports notifications

## Console Logging

The app includes comprehensive logging with emojis for easy debugging:
- 🔵 Initialization events
- 🔍 Scanning events
- 📱 Device discovery
- 🔗 Connection events
- 📤 Data sending
- 📥 Data receiving
- ✅ Success events
- ❌ Error events

## Future Enhancements

- [ ] Support for multiple simultaneous connections
- [ ] Custom message input
- [ ] RSSI signal strength indicator
- [ ] Connection history
- [ ] Characteristic browser
- [ ] Data format options (hex, ASCII, etc.)
- [ ] Peripheral mode support

## License

This project is created for demonstration purposes.

## Author

Rahul Pathania

## Date

March 6, 2026
