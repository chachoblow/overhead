import OverheadSetupKit
import SwiftUI

/// Finds devices whose setup window is open.
struct DeviceListView: View {
    @Environment(SetupCentral.self) private var central
    @State private var selected: DiscoveredDevice?
    @State private var showHelp = false

    var body: some View {
        NavigationStack {
            List {
                switch central.power {
                case .off:
                    Label("Turn on Bluetooth to find your Overhead.", systemImage: "antenna.radiowaves.left.and.right.slash")
                case .unauthorized:
                    Label("Allow Bluetooth for Overhead in Settings.", systemImage: "lock")
                case .unsupported:
                    Label("This device has no Bluetooth LE.", systemImage: "xmark.octagon")
                case .unknown, .on:
                    EmptyView()
                }

                Section {
                    if central.devices.isEmpty && central.power == .on {
                        HStack(spacing: 12) {
                            ProgressView()
                            Text("Looking for your Overhead…")
                                .foregroundStyle(.secondary)
                        }
                    }
                    ForEach(central.devices) { device in
                        Button {
                            selected = device
                        } label: {
                            HStack {
                                Image(systemName: "dot.radiowaves.left.and.right")
                                Text(device.name)
                                    .foregroundStyle(.primary)
                                Spacer()
                                SignalBars(rssi: device.rssi)
                            }
                        }
                    }
                } header: {
                    Text("Nearby")
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Keep this iPhone near your Overhead.")
                        Button("Not Showing Up?") { showHelp = true }
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Overhead Setup")
            .sheet(isPresented: $showHelp) { NotShowingUpSheet() }
            .navigationDestination(item: $selected) { device in
                SetupView(device: device)
            }
        }
        .onAppear { central.startScan() }
        .onChange(of: selected) { _, now in
            if now == nil { central.startScan() } else { central.stopScan() }
        }
    }
}

/// Why a device might not be listed: when an Overhead offers setup (0087).
private struct NotShowingUpSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                tip("Is it plugged in?", "When it's ready, its display says SETUP.")
                tip("Already set up?", "It only shows up while it's in setup. Hold its knob while plugging it in, and let go when the display says to.")
                tip("Waited more than 10 minutes?", "Setup closes after 10 minutes without a phone. Unplug it and plug it back in.")
                tip("Still nothing?", "Turn Bluetooth off and on in Settings, then come back.")
            }
            .navigationTitle("Not Showing Up?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func tip(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.headline)
            Text(detail).font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

struct SignalBars: View {
    let rssi: Int

    var body: some View {
        let bars = rssi >= -60 ? 3 : rssi >= -75 ? 2 : 1
        Image(systemName: "cellularbars", variableValue: Double(bars) / 3)
            .foregroundStyle(.secondary)
            .accessibilityLabel("\(rssi) dBm")
    }
}
