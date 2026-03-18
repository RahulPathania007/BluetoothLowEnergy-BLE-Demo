//
//  BLEConnectionState.swift
//  BLE Demo
//
//  Created by Rahul Pathania on 06/03/26.
//


import Foundation

enum BLEConnectionState: String {
    case idle
    case scanning
    case connecting
    case connected
    case disconnected
    case error
}