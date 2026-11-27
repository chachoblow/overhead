import OverheadSetupKit
import SwiftUI

/// One device: connect and pair, show its status, then send Wi-Fi and location.
struct SetupView: View {
    let device: DiscoveredDevice

    @Environment(SetupCentral.self) private var central
    @Environment(LocationProvider.self) private var location

    @State private var info: Info?
    @State private var connectError: String?
    @State private var networks: [Network] = []
    @State private var scanOK = true
    @State private var scanning = false
    /// The chosen network: set when its password sheet closes on Join.
    @State private var ssid = ""
    @State private var otherNetwork = false
    @State private var passphrase = ""
    /// The network whose password sheet is open.
    @State private var joining: JoinTarget?
    @State private var joinPhase: JoinPhase = .idle
    @State private var manualLocation = false
    @State private var manualLat = ""
    @State private var manualLon = ""
    @State private var formError: String?
    @State private var job: Job?

    enum Job: Equatable {
        case testing
        case reconnecting
        case finished(ConfigureResult)
        /// The link dropped during the test and the device didn't come back
        /// to setup, which is what it does after saving.
        case vanished
        case failed(String)
    }

    var body: some View {
        Group {
            if let info {
                form(info)
            } else {
                connecting
            }
        }
        .navigationTitle(device.name)
        .navigationBarTitleDisplayMode(.inline)
        .task { await connect() }
        .onDisappear { central.disconnect() }
        .sheet(item: Binding(get: { job.map(JobBox.init) }, set: { job = $0?.job })) { box in
            JobSheet(job: box.job, onDone: { done(box.job) })
                .interactiveDismissDisabled(box.job == .testing || box.job == .reconnecting)
        }
        .sheet(item: $joining) { target in
            PasswordSheet(
                target: target,
                initialPassphrase: target.ssid == ssid && target.other == otherNetwork ? passphrase : "",
                phase: joinPhase,
                checksNow: central.canTestWifi,
                onJoin: { t in Task { await tryNetwork(t, other: target.other) } },
                onCancel: { joining = nil })
            .interactiveDismissDisabled(joinPhase.busy)
        }
    }

    // MARK: Connecting

    private var connecting: some View {
        VStack(spacing: 20) {
            if let connectError {
                Image(systemName: "exclamationmark.triangle")
                    .font(.largeTitle)
                Text(connectError)
                    .multilineTextAlignment(.center)
                Button("Try Again") { Task { await connect() } }
                    .buttonStyle(.borderedProminent)
            } else {
                ProgressView()
                switch central.link {
                case let .connecting(attempt):
                    Text(attempt > 1 ? "Connecting (try \(attempt))…" : "Connecting…")
                case .pairing, .ready:
                    Text("Pairing…")
                    Text("Enter the code shown on your Overhead.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                case .idle:
                    Text("Connecting…")
                }
            }
        }
        .padding(32)
    }

    private func connect() async {
        connectError = nil
        info = nil
        do {
            try await central.connect(device.id)
            info = try await central.getInfo()
            if location.site == nil { location.request() }
            await scan()
        } catch {
            connectError = error.localizedDescription
        }
    }

    // MARK: Form

    @ViewBuilder
    private func form(_ info: Info) -> some View {
        Form {
            Section("Wi-Fi") {
                if scanning && networks.isEmpty {
                    HStack(spacing: 12) {
                        ProgressView()
                        Text("Asking your Overhead for networks…").foregroundStyle(.secondary)
                    }
                }
                if !scanOK {
                    Text("Your Overhead's scan failed. Try again, or type the network name.")
                        .foregroundStyle(.secondary)
                }
                ForEach(networks, id: \.self) { n in
                    Button {
                        open(JoinTarget(ssid: n.ssid, other: false))
                    } label: {
                        HStack {
                            Image(systemName: "checkmark")
                                .opacity(!otherNetwork && ssid == n.ssid ? 1 : 0)
                            Text(n.ssid.isEmpty ? "(hidden)" : n.ssid)
                                .foregroundStyle(n.security.supported ? .primary : .secondary)
                            Spacer()
                            if n.security == .open {
                                Text("No password").font(.caption).foregroundStyle(.secondary)
                            } else if n.security == .unsupported {
                                Text("Not supported").font(.caption).foregroundStyle(.secondary)
                            } else {
                                Image(systemName: "lock.fill").font(.caption).foregroundStyle(.secondary)
                            }
                            SignalBars(rssi: Int(n.rssiDbm))
                        }
                    }
                    .disabled(!n.security.supported || n.ssid.isEmpty)
                }
                Button {
                    open(JoinTarget(ssid: otherNetwork ? ssid : "", other: true))
                } label: {
                    HStack {
                        Image(systemName: "checkmark").opacity(otherNetwork ? 1 : 0)
                        Text(otherNetwork ? ssid : "Other network…").foregroundStyle(.primary)
                    }
                }
            }

            Section {
                Button("Scan Again") { Task { await scan() } }
                    .disabled(scanning)
            }

            Section {
                if manualLocation {
                    coordinateField("Latitude", example: "51.4779", text: $manualLat)
                    coordinateField("Longitude", example: "-0.0015", text: $manualLon)
                } else {
                    phoneLocation
                }
                Toggle("Enter coordinates", isOn: $manualLocation)
            } header: {
                Text("Location")
            } footer: {
                if manualLocation {
                    Text("Decimal degrees; west and south are negative. To find them, drop a pin in Maps and swipe up on it. Your Overhead tracks satellites from here. It's stored on the device only.")
                } else {
                    Text("Your Overhead tracks satellites from here. It's stored on the device only.")
                }
            }

            Section {
                Button {
                    Task { await save() }
                } label: {
                    Text("Save to Overhead").frame(maxWidth: .infinity)
                }
                .disabled(ssid.isEmpty || passphrase.isEmpty)
                if let formError {
                    Text(formError).foregroundStyle(.red)
                }
            }

            Section {
                NavigationLink {
                    DeviceInfoView(info: info)
                } label: {
                    LabeledContent("Device Info", value: info.version)
                }
            }
        }
    }

    private func coordinateField(_ label: String, example: String, text: Binding<String>) -> some View {
        HStack {
            Text(label).frame(width: 100, alignment: .leading)
            TextField(example, text: text)
                .keyboardType(.numbersAndPunctuation)
                .autocorrectionDisabled()
        }
    }

    @ViewBuilder
    private var phoneLocation: some View {
        switch location.state {
        case .idle:
            Button("Use This iPhone's Location") { location.request() }
        case .locating:
            HStack(spacing: 12) {
                ProgressView()
                Text("Finding this iPhone's location…").foregroundStyle(.secondary)
            }
        case .found:
            if let s = location.site {
                LabeledContent("This iPhone", value: String(format: "%.4f, %.4f", s.lat, s.lon))
            }
            Button("Update") { location.request() }
        case .denied:
            Text("Location access is off for Overhead. Allow it in Settings, or enter coordinates.")
                .foregroundStyle(.secondary)
        case let .failed(why):
            Text("Couldn't get a location (\(why)).").foregroundStyle(.secondary)
            Button("Try Again") { location.request() }
        }
    }

    private func open(_ target: JoinTarget) {
        joinPhase = .idle
        joining = target
    }

    /// The password sheet's Join: the device tries the network (version 2
    /// devices); on `joined` the sheet closes and the network is chosen.
    /// Older devices only check it when saving.
    private func tryNetwork(_ t: TestWifi, other: Bool) async {
        if let bad = t.check() {
            joinPhase = .failed(bad.message)
            return
        }
        guard central.canTestWifi else {
            choose(t, other: other)
            return
        }
        joinPhase = .testing
        do {
            switch try await central.testWifi(t) {
            case .result(.joined):
                choose(t, other: other)
            case let .result(r):
                joinPhase = .failed(r.message)
            case .lostWhileTesting:
                await recoverTest(t, other: other)
            }
        } catch {
            joinPhase = .failed(error.localizedDescription)
        }
    }

    /// The link dropped while the device tried the network: it stays in
    /// setup, so reconnect (pairing again) and read the result it kept.
    private func recoverTest(_ t: TestWifi, other: Bool) async {
        joinPhase = .reconnecting
        guard await central.waitForAdvertising(device.id, since: Date(), timeout: 60) else {
            lostDevice("Your Overhead stopped answering. Hold its knob while powering it on to open setup again.")
            return
        }
        do {
            try await central.connect(device.id)
            let i = try await central.getInfo()
            info = i
            switch i.lastTest {
            case .joined?: choose(t, other: other)
            case let r?: joinPhase = .failed(r.message)
            case nil: joinPhase = .failed("Your Overhead has no result for that attempt. Try again.")
            }
        } catch {
            lostDevice(error.localizedDescription)
        }
    }

    private func lostDevice(_ why: String) {
        joining = nil
        joinPhase = .idle
        info = nil
        connectError = why
    }

    private func choose(_ t: TestWifi, other: Bool) {
        ssid = t.ssid
        passphrase = t.passphrase
        otherNetwork = other
        joinPhase = .idle
        joining = nil
    }

    private func scan() async {
        scanning = true
        defer { scanning = false }
        do {
            let (list, ok) = try await central.scanNetworks()
            networks = list
            scanOK = ok
        } catch {
            formError = error.localizedDescription
        }
    }

    // MARK: Saving

    private enum Site {
        case ok(lat: Double, lon: Double, alt: Double)
        case problem(String)
    }

    private func site() -> Site {
        guard manualLocation else {
            guard let s = location.site else { return .problem("Waiting for this iPhone's location.") }
            return .ok(lat: s.lat, lon: s.lon, alt: s.alt)
        }
        guard let lat = Self.degrees(manualLat) else {
            return .problem("Enter the latitude in decimal degrees, for example 51.4779.")
        }
        guard (-90...90).contains(lat) else { return .problem("Latitude must be between -90 and 90.") }
        guard let lon = Self.degrees(manualLon) else {
            return .problem("Enter the longitude in decimal degrees, for example -0.0015.")
        }
        guard (-180...180).contains(lon) else { return .problem("Longitude must be between -180 and 180.") }
        return .ok(lat: lat, lon: lon, alt: 0)
    }

    /// Decimal degrees, accepting a comma as the decimal separator.
    private static func degrees(_ text: String) -> Double? {
        Double(text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
    }

    private func save() async {
        formError = nil
        let lat: Double, lon: Double, alt: Double
        switch site() {
        case let .ok(la, lo, al): (lat, lon, alt) = (la, lo, al)
        case let .problem(why):
            formError = why
            return
        }
        let c = Configure(ssid: ssid, passphrase: passphrase, latDeg: lat, lonDeg: lon, altM: alt)
        if let problem = c.check() {
            formError = problem.message
            return
        }
        job = .testing
        do {
            switch try await central.configure(c) {
            case let .result(r):
                job = .finished(r)
            case .lostWhileTesting:
                await recover()
            }
        } catch {
            job = .failed(error.localizedDescription)
        }
    }

    /// The link dropped while the device tested the network: if it comes back
    /// to setup, reconnect (pairing again) and read the result it kept.
    private func recover() async {
        job = .reconnecting
        let since = Date()
        guard await central.waitForAdvertising(device.id, since: since, timeout: 60) else {
            job = .vanished
            return
        }
        do {
            try await central.connect(device.id)
            let i = try await central.getInfo()
            info = i
            if let r = i.lastResult {
                job = .finished(r)
            } else {
                job = .failed("Your Overhead has no result for that attempt. Try saving again.")
            }
        } catch {
            job = .failed(error.localizedDescription)
        }
    }

    private func done(_ finished: Job) {
        job = nil
        switch finished {
        case .finished(.saved), .vanished:
            central.disconnect()
        case .failed:
            if case .ready = central.link {} else { info = nil; Task { await connect() } }
        default:
            break
        }
    }
}

/// A network whose password sheet is open; `other`: typed, not scanned.
struct JoinTarget: Identifiable, Equatable {
    var ssid: String
    var other: Bool
    var id: String { "\(other) \(ssid)" }
}

enum JoinPhase: Equatable {
    case idle
    case testing
    case reconnecting
    case failed(String)

    var busy: Bool { self == .testing || self == .reconnecting }
}

/// Asks for a network's password; Join has your Overhead try it.
private struct PasswordSheet: View {
    let target: JoinTarget
    let phase: JoinPhase
    let checksNow: Bool
    let onJoin: (TestWifi) -> Void
    let onCancel: () -> Void

    @State private var name: String
    @State private var passphrase: String
    @State private var reveal = false
    @FocusState private var focus: Field?

    private enum Field { case name, passphrase }

    init(
        target: JoinTarget, initialPassphrase: String, phase: JoinPhase, checksNow: Bool,
        onJoin: @escaping (TestWifi) -> Void, onCancel: @escaping () -> Void
    ) {
        self.target = target
        self.phase = phase
        self.checksNow = checksNow
        self.onJoin = onJoin
        self.onCancel = onCancel
        _name = State(initialValue: target.ssid)
        _passphrase = State(initialValue: initialPassphrase)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if target.other {
                        TextField("Network name", text: $name)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .focused($focus, equals: .name)
                            .submitLabel(.next)
                            .onSubmit { focus = .passphrase }
                    }
                    HStack {
                        Group {
                            if reveal {
                                TextField("Password", text: $passphrase)
                            } else {
                                SecureField("Password", text: $passphrase)
                            }
                        }
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focus, equals: .passphrase)
                        .submitLabel(.join)
                        .onSubmit(join)
                        Button {
                            reveal.toggle()
                        } label: {
                            Image(systemName: reveal ? "eye.slash" : "eye")
                        }
                        .buttonStyle(.borderless)
                    }
                } footer: {
                    footer
                }
                .disabled(phase.busy)
            }
            .navigationTitle(target.other ? "Other Network" : target.ssid)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel).disabled(phase.busy)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if phase.busy {
                        ProgressView()
                    } else {
                        Button("Join", action: join).disabled(name.isEmpty || passphrase.isEmpty)
                    }
                }
            }
            .onAppear { focus = target.other && name.isEmpty ? .name : .passphrase }
        }
        .presentationDetents([.medium, .large])
    }

    @ViewBuilder
    private var footer: some View {
        switch phase {
        case .idle:
            if !checksNow {
                Text("Your Overhead checks the password when you save.")
            }
        case .testing:
            Text("Your Overhead is trying the network. This takes up to 20 seconds.")
        case .reconnecting:
            Text("The connection dropped while your Overhead tried the network. If your iPhone asks, enter the new code from its display.")
        case let .failed(why):
            Text(why).foregroundStyle(.red)
        }
    }

    private func join() {
        guard !phase.busy, !name.isEmpty, !passphrase.isEmpty else { return }
        onJoin(TestWifi(ssid: name, passphrase: passphrase))
    }
}

private struct JobBox: Identifiable {
    let job: SetupView.Job
    var id: String { "\(job)" }
}

private struct JobSheet: View {
    let job: SetupView.Job
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            switch job {
            case .testing:
                ProgressView().controlSize(.large)
                Text("Testing the network…").font(.headline)
                Text("Your Overhead is joining your Wi-Fi to check it. This takes up to 20 seconds.")
                    .foregroundStyle(.secondary)
            case .reconnecting:
                ProgressView().controlSize(.large)
                Text("Reconnecting…").font(.headline)
                Text("The connection dropped while your Overhead tested the network. If your iPhone asks, enter the new code from its display.")
                    .foregroundStyle(.secondary)
            case let .finished(r):
                Image(systemName: r == .saved ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(r == .saved ? .green : .red)
                Text(r.message)
                Button(r == .saved ? "Done" : "Back", action: onDone).buttonStyle(.borderedProminent)
            case .vanished:
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 56))
                Text("Your Overhead left setup, which it does after saving. If its display shows the radar, you're done.")
                Button("Done", action: onDone).buttonStyle(.borderedProminent)
            case let .failed(why):
                Image(systemName: "exclamationmark.triangle").font(.system(size: 56))
                Text(why)
                Button("Back", action: onDone).buttonStyle(.borderedProminent)
            }
            Spacer()
        }
        .multilineTextAlignment(.center)
        .padding(32)
        .presentationDetents([.medium])
    }
}

/// Read-only device status (0087), one row away from the form.
struct DeviceInfoView: View {
    let info: Info

    var body: some View {
        List {
            Section {
                StatusRows(info: info)
            } footer: {
                Text("Your Overhead shows this too: press its knob while it's running.")
            }
        }
        .navigationTitle("Device Info")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct StatusRows: View {
    let info: Info

    var body: some View {
        Group {
            LabeledContent("Version", value: "\(info.version) (build \(info.build))")
            LabeledContent("Channel", value: info.channel.label)
            LabeledContent("Wi-Fi", value: info.wifiStored ? (info.ssid.isEmpty ? "Saved" : info.ssid) : "Not saved")
            LabeledContent("Location", value: info.siteStored ? "Saved" : "Not saved")
            LabeledContent("Last data fetch", value: lastFetch)
            if info.failedBuild != 0 {
                LabeledContent("Last failed update", value: "Build \(info.failedBuild)")
            }
            if let r = info.lastResult {
                LabeledContent("Last attempt", value: r == .saved ? "Saved" : "\(r)")
            }
            LabeledContent("MAC", value: info.macString)
        }
    }

    private var lastFetch: String {
        guard info.lastFetchUnixS > 0 else { return "Never" }
        let d = Date(timeIntervalSince1970: TimeInterval(info.lastFetchUnixS))
        return d.formatted(.relative(presentation: .named))
    }
}
