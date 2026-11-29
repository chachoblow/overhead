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
                if let problem {
                    Section {
                        Label(problem.text, systemImage: problem.symbol)
                    }
                    .plainRows()
                }

                Section {
                    if central.devices.isEmpty && central.power == .on {
                        HStack(spacing: 12) {
                            ProgressView()
                            Text("Looking for your Overhead…")
                                .foregroundStyle(Color.pageSecondary)
                        }
                    }
                    ForEach(central.devices) { device in
                        Button {
                            selected = device
                        } label: {
                            HStack {
                                Image(systemName: "dot.radiowaves.left.and.right")
                                Text(device.name)
                                Spacer()
                                SignalBars(rssi: device.rssi)
                            }
                        }
                        .foregroundStyle(Color.pageText)
                    }
                } header: {
                    SectionLabel("Nearby")
                } footer: {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Keep this iPhone near your Overhead.")
                        Button("Not showing up?") { showHelp = true }
                            .buttonStyle(.underlined)
                            .font(.plex(.footnote, medium: true))
                    }
                    .font(.plex(.footnote))
                    .foregroundStyle(Color.pageSecondary)
                }
                .plainRows()
            }
            .pageList()
            .navigationTitle("Overhead")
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

    private var problem: (text: String, symbol: String)? {
        switch central.power {
        case .off: ("Turn on Bluetooth to find your Overhead.", "antenna.radiowaves.left.and.right.slash")
        case .unauthorized: ("Allow Bluetooth for Overhead in Settings.", "lock")
        case .unsupported: ("This iPhone has no Bluetooth LE.", "xmark.octagon")
        case .unknown, .on: nil
        }
    }
}

/// Why a device might not be listed: when an Overhead offers setup (0087).
private struct NotShowingUpSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    tip("Is it plugged in?", "When it's ready, its display says SETUP.")
                    tip("Already set up?", "It only shows up while it's in setup. Hold its knob while plugging it in, and let go when the display says to.")
                    tip("Waited more than 10 minutes?", "Setup closes after 10 minutes without a phone. Unplug it and plug it back in.")
                    tip("Still nothing?", "Turn Bluetooth off and on in Settings, then come back.")
                }
                .plainRows()
            }
            .pageList()
            .navigationTitle("Not Showing Up?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .pageSheet()
    }

    private func tip(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.plex(.body, medium: true))
            Text(detail).font(.plex(.subheadline)).foregroundStyle(Color.pageSecondary)
        }
        .padding(.vertical, 4)
    }
}

struct SignalBars: View {
    let rssi: Int

    var body: some View {
        let bars = rssi >= -60 ? 3 : rssi >= -75 ? 2 : 1
        Image(systemName: "cellularbars", variableValue: Double(bars) / 3)
            .foregroundStyle(Color.pageSecondary)
            .accessibilityLabel("\(rssi) dBm")
    }
}
