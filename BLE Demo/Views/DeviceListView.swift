//
//  DeviceListView.swift
//  BLE Demo
//
//  Created by Rahul Pathania on 06/03/26.
//


import SwiftUI

struct DeviceListView: View {

    @StateObject var viewModel = BLEViewModel()

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Status Header
                statusHeader
                
                // Error Message
                if !viewModel.errorMessage.isEmpty {
                    errorBanner
                }
                
                // Main Content
                if viewModel.state == .connected {
                    connectedView
                } else {
                    scanningView
                }
            }
            .navigationTitle("BLE Scanner")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Status Header
    private var statusHeader: some View {
        VStack(spacing: 8) {
            HStack {
                Circle()
                    .fill(statusColor)
                    .frame(width: 12, height: 12)
                
                Text(viewModel.state.displayText)
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            
            // Show device name when connecting or connected
            if !viewModel.connectedDeviceName.isEmpty && 
               (viewModel.state == .connecting || viewModel.state == .connected) {
                Text(viewModel.connectedDeviceName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            if viewModel.state == .scanning {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
    }
    
    // MARK: - Error Banner
    private var errorBanner: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            Text(viewModel.errorMessage)
                .font(.subheadline)
                .foregroundColor(.primary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.orange.opacity(0.2))
    }
    
    // MARK: - Scanning View
    private var scanningView: some View {
        VStack(spacing: 16) {
            // Show connecting state
            if viewModel.state == .connecting {
                connectingView
            } else if viewModel.devices.isEmpty && viewModel.state != .scanning {
                emptyStateView
            } else {
                deviceList
            }
            
            // Show scan button only when not connecting
            if viewModel.state != .connecting {
                scanButton
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("No Devices Found")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Tap 'Scan for Devices' to start searching")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
        }
    }
    
    // MARK: - Connecting View
    private var connectingView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
                .scaleEffect(1.5)
            
            Text("Connecting to")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(viewModel.connectedDeviceName)
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Please wait...")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            // Cancel button
            Button(action: {
                viewModel.disconnect()
            }) {
                HStack {
                    Image(systemName: "xmark.circle.fill")
                    Text("Cancel")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding()
        }
    }
    
    // MARK: - Device List
    private var deviceList: some View {
        List {
            Section(header: Text("Available Devices (\(viewModel.devices.count))")) {
                ForEach(viewModel.devices) { device in
                    DeviceRowView(device: device) {
                        viewModel.connect(device)
                    }
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
    }
    
    // MARK: - Scan Button
    private var scanButton: some View {
        Button(action: {
            if viewModel.state == .scanning {
                viewModel.stopScanning()
            } else {
                viewModel.scanDevices()
            }
        }) {
            HStack {
                Image(systemName: viewModel.state == .scanning ? "stop.circle.fill" : "magnifyingglass")
                Text(viewModel.state == .scanning ? "Stop Scanning" : "Scan for Devices")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(viewModel.state == .scanning ? Color.red : Color.blue)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .padding()
        .disabled(viewModel.state == .connecting)
    }
    
    // MARK: - Connected View
    private var connectedView: some View {
        VStack(spacing: 20) {
            // Connected Device Info
            VStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.green)
                
                Text("Connected")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(viewModel.connectedDeviceName)
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.green.opacity(0.1))
            .cornerRadius(12)
            .padding()
            
            Divider()
            
            // Send Message Section
            VStack(spacing: 16) {
                Text("Send Data")
                    .font(.headline)
                
                Button(action: {
                    viewModel.sendData()
                }) {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text("Send 'Hello Device'")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                
                // Acknowledgement
                if !viewModel.acknowledgement.isEmpty {
                    HStack {
                        Image(systemName: viewModel.acknowledgement.contains("✅") ? "checkmark.circle.fill" : "info.circle.fill")
                            .foregroundColor(viewModel.acknowledgement.contains("✅") ? .green : .orange)
                        Text(viewModel.acknowledgement)
                            .font(.subheadline)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }
            }
            
            Divider()
            
            // Response Section
            VStack(alignment: .leading, spacing: 12) {
                Text("Response from Device")
                    .font(.headline)
                    .padding(.horizontal)
                
                ScrollView {
                    Text(viewModel.response.isEmpty ? "No response yet..." : viewModel.response)
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(viewModel.response.isEmpty ? .secondary : .primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
                .frame(height: 100)
                .padding(.horizontal)
            }
            
            Spacer()
            
            // Disconnect Button
            Button(action: {
                viewModel.disconnect()
            }) {
                HStack {
                    Image(systemName: "xmark.circle.fill")
                    Text("Disconnect")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding()
        }
    }
    
    // MARK: - Helper Properties
    private var statusColor: Color {
        switch viewModel.state {
        case .idle:
            return .gray
        case .scanning:
            return .blue
        case .connecting:
            return .orange
        case .connected:
            return .green
        case .disconnected:
            return .gray
        case .error:
            return .red
        }
    }
}

extension BLEConnectionState {
    var displayText: String {
        switch self {
        case .idle:
            return "Ready"
        case .scanning:
            return "Scanning..."
        case .connecting:
            return "Connecting..."
        case .connected:
            return "Connected"
        case .disconnected:
            return "Disconnected"
        case .error:
            return "Error"
        }
    }
}