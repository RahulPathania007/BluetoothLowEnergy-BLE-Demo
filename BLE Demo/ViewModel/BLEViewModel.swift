//
//  BLEViewModel.swift
//  BLE Demo
//
//  Created by Rahul Pathania on 06/03/26.
//


import Foundation

class BLEViewModel: ObservableObject {

    @Published var devices: [BLEDevice] = []
    @Published var state: BLEConnectionState = .idle
    @Published var response: String = ""
    @Published var acknowledgement: String = ""
    @Published var errorMessage: String = ""
    @Published var connectedDeviceName: String = ""
    
    private let manager = BLEManager()

    init() {
        // Observe manager's published properties
        manager.$devices.assign(to: &$devices)
        manager.$connectionState.assign(to: &$state)
        manager.$receivedMessage.assign(to: &$response)
        manager.$acknowledgement.assign(to: &$acknowledgement)
        manager.$errorMessage.assign(to: &$errorMessage)
        manager.$connectedDeviceName.assign(to: &$connectedDeviceName)
    }

    func scanDevices() {
        manager.startScanning()
    }
    
    func stopScanning() {
        manager.stopScanning()
    }

    func connect(_ device: BLEDevice) {
        manager.connect(to: device)
    }
    
    func disconnect() {
        manager.disconnect()
    }

    func sendData() {
        manager.sendMessage()
    }
}