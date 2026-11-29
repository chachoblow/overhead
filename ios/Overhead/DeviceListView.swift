import OverheadSetupKit
import SwiftUI

/// Finds devices whose setup window is open.
struct DeviceListView: View {
    @Environment(SetupCentral.self) private var central
    @State private var selected: DiscoveredDevice?
    @State private var showHelp = false
    @State private var showHow = false
    @Environment(DeviceMemory.self) private var memory
    /// "Set up another Overhead" was tapped: show the full search even
    /// though some are remembered. Remembered devices alone show set-up home.
    @State private var searching = false
    /// The finish page, shown over the whole stack after a save.
    @State private var finished: SavedSetup?
    /// Pairing didn't finish on the last device: a quiet line under Nearby.
    @State private var pairingStopped = false

    var body: some View {
        NavigationStack {
            List {
                if let problem {
                    Section {
                        Label(problem.text, systemImage: problem.symbol)
                    }
                    .cardRows()
                }

                if memory.devices.isEmpty || searching {
                    nearby
                    if !memory.devices.isEmpty {
                        remembered
                    }
                } else {
                    remembered
                    // An Overhead in setup nearby: tap it to change its
                    // Wi-Fi or location. No search spinner while idle.
                    if !central.devices.isEmpty { nearbyRows }
                    Section {
                        Button("Set up another Overhead") { searching = true }
                            .buttonStyle(.textLink)
                    }
                    .cardRows()
                }
            }
            .pageList()
            .navigationTitle("Overhead")
            .toolbar {
                if searching && !memory.devices.isEmpty {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { searching = false }
                    }
                }
            }
            .sheet(isPresented: $showHelp) { NotShowingUpSheet() }
            .sheet(isPresented: $showHow) { BackInSetupSheet() }
            .navigationDestination(item: $selected) { device in
                SetupView(device: device, onSaved: { saved in
                    finished = saved
                    memory.record(SetUpDevice(
                        name: device.name, peripheral: device.id, ssid: saved.ssid,
                        lat: saved.lat, lon: saved.lon, date: .now))
                    searching = false
                }, onPairingCancelled: {
                    pairingStopped = true
                    selected = nil
                })
            }
        }
        // Presented from the stack, not the device page, so the device page
        // can pop underneath while it's up: Done then lands on the list.
        .fullScreenCover(isPresented: Binding(get: { finished != nil }, set: { if !$0 { finished = nil } })) {
            if let finished {
                DoneView(ssid: finished.ssid, lat: finished.lat, lon: finished.lon) { self.finished = nil }
                    .onAppear {
                        var quiet = Transaction()
                        quiet.disablesAnimations = true
                        withTransaction(quiet) { selected = nil }
                    }
            }
        }
        .onAppear { central.startScan() }
        .onChange(of: selected) { _, now in
            if now != nil { pairingStopped = false }
            if now == nil {
                // Back from a device (or its finish page): drop its link.
                central.disconnect()
                central.startScan()
            } else { central.stopScan() }
        }
    }

    /// Set-up home: what this iPhone sent to each Overhead it set up.
    @ViewBuilder
    private var remembered: some View {
        let one = memory.devices.count == 1
        Section {
            ForEach(memory.devices) { device in
                SetUpRow(device: device, headline: one && !searching)
                    .swipeActions {
                        Button("Remove", role: .destructive) { forget(device) }
                    }
                    .contextMenu {
                        Button("Remove from This iPhone", systemImage: "trash", role: .destructive) { forget(device) }
                    }
            }
        } header: {
            if !one || searching { SectionLabel(one ? "Set up" : "Your Overheads") }
        } footer: {
            VStack(alignment: .leading, spacing: 8) {
                Text(one ? "To change its Wi-Fi or location, put it back in setup." : "To change an Overhead's Wi-Fi or location, put it back in setup.")
                Button("How?") { showHow = true }
                    .buttonStyle(.textLink)
                    .font(.plex(.footnote, medium: true))
            }
            .font(.plex(.footnote))
            .foregroundStyle(Color.pageSecondary)
        }
        .cardRows()
    }

    /// Overheads in setup right now, on set-up home (no spinner or help).
    private var nearbyRows: some View {
        Section {
            ForEach(central.devices) { deviceButton($0) }
        } header: {
            SectionLabel("In setup nearby")
        }
        .cardRows()
    }

    private func deviceButton(_ device: DiscoveredDevice) -> some View {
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

    private func forget(_ device: SetUpDevice) {
        memory.remove(device.name)
        if memory.devices.isEmpty { searching = false }
    }

    @ViewBuilder
    private var nearby: some View {
        Section {
            if central.devices.isEmpty && central.power == .on {
                HStack(spacing: 12) {
                    ProgressView()
                    Text("Looking for your Overhead…")
                        .foregroundStyle(Color.pageSecondary)
                }
            }
            ForEach(central.devices) { deviceButton($0) }
        } header: {
            SectionLabel("Nearby")
        } footer: {
            VStack(alignment: .leading, spacing: 8) {
                if pairingStopped {
                    Text("Pairing didn't finish. Tap your Overhead to try again.")
                        .foregroundStyle(Color.pageText)
                }
                Text("Keep this iPhone near your Overhead.")
                Button("Not showing up?") { showHelp = true }
                    .buttonStyle(.textLink)
                    .font(.plex(.footnote, medium: true))
            }
            .font(.plex(.footnote))
            .foregroundStyle(Color.pageSecondary)
        }
        .cardRows()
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
        // Plain items on the page, like the knob-hold sheet: tips, not rows.
        TipPage("Not Showing Up?", done: { dismiss() }) {
            tip("Is it plugged in?", "When it's ready, its display says SETUP.")
            tip("Already set up?", "It only shows up while it's in setup. Hold its knob while plugging it in, and let go when the display says to.")
            tip("Waited more than 10 minutes?", "Setup closes after 10 minutes without a phone. Unplug it and plug it back in.")
            tip("Still nothing?", "Turn Bluetooth off and on in Settings, then come back.")
        }
    }
}

/// How to reopen setup on a device that's running: the knob hold (0087).
private struct BackInSetupSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        // Plain text on the page: it's one short instruction, not a list.
        TipPage("Put It Back in Setup", done: { dismiss() }) {
            Text("Hold the knob in while you plug your Overhead in. After about 3 seconds the display says to let go. Then come back here.")
            Text("If you keep holding past 10 seconds, it offers to erase everything instead. Unplug it to cancel.")
                .font(.plex(.subheadline))
                .foregroundStyle(Color.pageSecondary)
        }
    }
}

/// A short help sheet: inline title, Done, and its content as plain text on
/// the page (no cards), starting a normal sheet's gap below the title.
private struct TipPage<Content: View>: View {
    let title: String
    let done: () -> Void
    @ViewBuilder let content: Content

    init(_ title: String, done: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.title = title
        self.done = done
        self.content = content()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) { content }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 20)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Color.pageBackground)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: done)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .pageSheet()
    }
}

private func tip(_ title: String, _ detail: String) -> some View {
    VStack(alignment: .leading, spacing: 3) {
        Text(title).font(.plex(.body, medium: true))
        Text(detail).font(.plex(.subheadline)).foregroundStyle(Color.pageSecondary)
    }
}

/// One remembered Overhead: name, then what was sent and when.
private struct SetUpRow: View {
    let device: SetUpDevice
    /// The only one: lead with "Your Overhead is set up", as after Done.
    let headline: Bool

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 3) {
                if headline {
                    Text("Your Overhead is set up")
                    Text(device.name).font(.plex(.subheadline)).foregroundStyle(Color.pageSecondary)
                } else {
                    Text(device.name)
                }
                Group {
                    Text("Wi-Fi: \(device.ssid)")
                    Text(String(format: "Location: %.4f, %.4f", device.lat, device.lon))
                    Text("Set up \(device.date, format: .relative(presentation: .named))")
                }
                .font(.plex(.subheadline))
                .foregroundStyle(Color.pageSecondary)
            }
        } icon: {
            Image(systemName: "checkmark.circle")
        }
        .padding(.vertical, 2)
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
