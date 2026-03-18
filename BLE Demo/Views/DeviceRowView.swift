//
//  DeviceRowView.swift
//  BLE Demo
//
//  Created by Rahul Pathania on 06/03/26.
//


import SwiftUI

struct DeviceRowView: View {

    let device: BLEDevice
    let connectAction: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Device Icon
            Image(systemName: deviceIcon)
                .font(.system(size: 24))
                .foregroundColor(.blue)
                .frame(width: 40, height: 40)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
            
            // Device Info
            VStack(alignment: .leading, spacing: 4) {
                Text(device.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(device.id.uuidString)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            // Connect Button
            Button(action: connectAction) {
                Text("Connect")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .cornerRadius(8)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
    }
    
    private var deviceIcon: String {
        let name = device.name.lowercased()
        if name.contains("mac") || name.contains("macbook") {
            return "laptopcomputer"
        } else if name.contains("iphone") {
            return "iphone"
        } else if name.contains("ipad") {
            return "ipad"
        } else if name.contains("watch") {
            return "applewatch"
        } else {
            return "antenna.radiowaves.left.and.right"
        }
    }
}