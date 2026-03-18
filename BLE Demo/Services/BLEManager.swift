//
//  BLEManager.swift
//  BLE Demo
//
//  Created by Rahul Pathania on 06/03/26.
//


import Foundation
import CoreBluetooth

class BLEManager: NSObject, ObservableObject {
    @Published var devices: [BLEDevice] = []
    @Published var connectionState: BLEConnectionState = .idle
    @Published var receivedMessage: String = ""
    @Published var acknowledgement: String = ""
    @Published var errorMessage: String = ""
    @Published var connectedDeviceName: String = ""

    private var centralManager: CBCentralManager!
    private var connectedPeripheral: CBPeripheral?
    private var writeCharacteristic: CBCharacteristic?

    override init() {
        super.init()
        print("🔵 BLEManager: Initializing CBCentralManager")
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }

    func startScanning() {
        print("🔍 BLEManager: startScanning() called")
        print("🔍 Current Bluetooth state: \(centralManager.state.rawValue)")
        
        guard centralManager.state == .poweredOn else {
            connectionState = .error
            errorMessage = "Bluetooth is not powered on"
            print("❌ Cannot scan - Bluetooth not powered on. State: \(centralManager.state.rawValue)")
            return
        }
        
        devices.removeAll()
        errorMessage = ""
        acknowledgement = ""
        connectionState = .scanning
        print("✅ Starting BLE scan for all peripherals...")
        centralManager.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
        print("✅ Scan started successfully")
    }
    
    func stopScanning() {
        print("� Stopping scan")
        centralManager.stopScan()
        if connectionState == .scanning {
            connectionState = .idle
        }
    }

    func connect(to device: BLEDevice) {
        print("🔗 Attempting to connect to: \(device.name)")
        stopScanning()
        connectionState = .connecting
        errorMessage = ""
        connectedDeviceName = device.name
        connectedPeripheral = device.peripheral
        centralManager.connect(device.peripheral, options: nil)
        
        // Set a timeout for connection
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
            guard let self = self else { return }
            if self.connectionState == .connecting {
                print("⏱️ Connection timeout")
                self.errorMessage = "Connection timeout - device not responding"
                self.connectionState = .error
                if let peripheral = self.connectedPeripheral {
                    self.centralManager.cancelPeripheralConnection(peripheral)
                }
            }
        }
    }
    
    func disconnect() {
        print("🔌 Disconnecting from device")
        if let peripheral = connectedPeripheral {
            centralManager.cancelPeripheralConnection(peripheral)
        }
        connectionState = .idle
        connectedDeviceName = ""
        acknowledgement = ""
        receivedMessage = ""
        writeCharacteristic = nil
    }

    func sendMessage() {
        print("📤 Attempting to send message...")
        guard let peripheral = connectedPeripheral else {
            print("❌ No connected peripheral")
            errorMessage = "No device connected"
            return
        }

        guard let characteristic = writeCharacteristic else {
            print("❌ No writable characteristic found")
            errorMessage = "Device doesn't support writing"
            return
        }

        let message = "Hello Device"
        let data = message.data(using: .utf8)!
        let writeType: CBCharacteristicWriteType = characteristic.properties.contains(.write) ? .withResponse : .withoutResponse
        
        print("✅ Sending to characteristic: \(characteristic.uuid)")
        print("📤 Message: '\(message)'")
        acknowledgement = "Sending..."
        peripheral.writeValue(data, for: characteristic, type: writeType)
        
        if writeType == .withoutResponse {
            acknowledgement = "Message sent (no acknowledgement available)"
        }
    }
}

extension BLEManager: CBCentralManagerDelegate {

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        print("🔵 BLEManager: Bluetooth state changed to: \(central.state.rawValue)")
        switch central.state {
        case .unknown:
            print("⚠️ State: Unknown")
            errorMessage = "Bluetooth state unknown"
        case .resetting:
            print("⚠️ State: Resetting")
            errorMessage = "Bluetooth is resetting"
        case .unsupported:
            print("❌ State: Unsupported")
            errorMessage = "Bluetooth not supported on this device"
            connectionState = .error
        case .unauthorized:
            print("❌ State: Unauthorized")
            errorMessage = "Bluetooth permission not granted"
            connectionState = .error
        case .poweredOff:
            print("❌ State: Powered Off")
            errorMessage = "Please turn on Bluetooth"
            connectionState = .error
        case .poweredOn:
            print("✅ State: Powered On - Ready to scan")
            errorMessage = ""
            if connectionState == .error {
                connectionState = .idle
            }
        @unknown default:
            print("⚠️ State: Unknown default")
            errorMessage = "Unknown Bluetooth state"
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {

        let name = peripheral.name ?? "Unknown"
        print("📱 Discovered device: \(name)")
        print("   UUID: \(peripheral.identifier)")
        print("   RSSI: \(RSSI)")

        let device = BLEDevice(
            id: peripheral.identifier,
            name: name,
            peripheral: peripheral
        )

        DispatchQueue.main.async {
            if !self.devices.contains(where: { $0.id == device.id }) {
                self.devices.append(device)
                print("✅ Added device to list. Total devices: \(self.devices.count)")
            }
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didConnect peripheral: CBPeripheral) {

        print("✅ Connected to: \(peripheral.name ?? "Unknown")")
        
        DispatchQueue.main.async {
            self.connectionState = .connected
            self.errorMessage = ""
        }

        peripheral.delegate = self
        print("🔍 Discovering services...")
        peripheral.discoverServices(nil)
    }
    
    func centralManager(_ central: CBCentralManager,
                        didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        print("❌ Failed to connect to: \(peripheral.name ?? "Unknown")")
        print("   Error: \(error?.localizedDescription ?? "Unknown error")")
        DispatchQueue.main.async {
            self.connectionState = .error
            self.errorMessage = "Failed to connect: \(error?.localizedDescription ?? "Device not responding")"
            self.connectedDeviceName = ""
        }
    }
    
    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        print("🔌 Disconnected from: \(peripheral.name ?? "Unknown")")
        if let error = error {
            print("❌ Disconnection error: \(error.localizedDescription)")
        }
        
        DispatchQueue.main.async {
            self.connectionState = .idle
            self.connectedPeripheral = nil
            self.writeCharacteristic = nil
            self.connectedDeviceName = ""
        }
    }
}

extension BLEManager: CBPeripheralDelegate {

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverServices error: Error?) {

        if let error = error {
            print("❌ Error discovering services: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.errorMessage = "Error discovering services"
            }
            return
        }
        
        print("✅ Discovered \(peripheral.services?.count ?? 0) services")
        peripheral.services?.forEach { service in
            print("   Service UUID: \(service.uuid)")
            peripheral.discoverCharacteristics(nil, for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {

        if let error = error {
            print("❌ Error discovering characteristics: \(error.localizedDescription)")
            return
        }
        
        print("✅ Discovered \(service.characteristics?.count ?? 0) characteristics for service \(service.uuid)")
        service.characteristics?.forEach { characteristic in
            print("   Characteristic UUID: \(characteristic.uuid)")
            print("   Properties: \(characteristic.properties)")
            
            // Find first writable characteristic
            if writeCharacteristic == nil &&
               (characteristic.properties.contains(.write) || characteristic.properties.contains(.writeWithoutResponse)) {
                writeCharacteristic = characteristic
                print("   ✅ Set as write characteristic")
            }
            
            // Subscribe to notifications if supported
            if characteristic.properties.contains(.notify) || characteristic.properties.contains(.indicate) {
                print("   📡 Subscribing to notifications for \(characteristic.uuid)")
                peripheral.setNotifyValue(true, for: characteristic)
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral,
                    didWriteValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        if let error = error {
            print("❌ Write failed: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.acknowledgement = "❌ Send failed: \(error.localizedDescription)"
            }
        } else {
            print("✅ Write successful to characteristic: \(characteristic.uuid)")
            DispatchQueue.main.async {
                self.acknowledgement = "✅ Message sent successfully"
            }
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {

        if let error = error {
            print("❌ Error reading characteristic: \(error.localizedDescription)")
            return
        }
        
        if let data = characteristic.value,
           let message = String(data: data, encoding: .utf8) {

            print("📥 Received message: '\(message)'")
            print("   From characteristic: \(characteristic.uuid)")
            
            DispatchQueue.main.async {
                self.receivedMessage = message
            }
        } else if let data = characteristic.value {
            print("📥 Received data (hex): \(data.map { String(format: "%02x", $0) }.joined())")
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateNotificationStateFor characteristic: CBCharacteristic,
                    error: Error?) {
        if let error = error {
            print("❌ Error updating notification state: \(error.localizedDescription)")
        } else {
            print("✅ Notification state updated for \(characteristic.uuid): \(characteristic.isNotifying)")
        }
    }
}
