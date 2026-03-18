//
//  BLEDevice.swift
//  BLE Demo
//
//  Created by Rahul Pathania on 06/03/26.
//


import Foundation
import CoreBluetooth

struct BLEDevice: Identifiable {
    let id: UUID
    let name: String
    let peripheral: CBPeripheral
}


