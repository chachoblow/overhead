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
    /// What was saved, for the finish page; shown once the job sheet is gone.
    @State private var saved: (ssid: String, lat: Double, lon: Double)?
    @State private var pendingDone = false
    @State private var showDone = false
    @Environment(\.dismiss) private var dismiss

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
        .background(Color.pageBackground)
        .sheet(item: Binding(get: { job.map(JobBox.init) }, set: { job = $0?.job }), onDismiss: {
            if pendingDone {
                pendingDone = false
                showDone = true
            }
        }) { box in
            JobSheet(job: box.job, onDone: { done(box.job) })
                .interactiveDismissDisabled(box.job == .testing || box.job == .reconnecting)
        }
        .fullScreenCover(isPresented: $showDone, onDismiss: {
            central.disconnect()
            dismiss()
        }) {
            if let saved {
                DoneView(ssid: saved.ssid, lat: saved.lat, lon: saved.lon) { showDone = false }
            }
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
                    .buttonStyle(.primary)
                    .frame(maxWidth: 220)
            } else {
                ProgressView()
                switch central.link {
                case let .connecting(attempt):
                    Text(attempt > 1 ? "Connecting (try \(attempt))…" : "Connecting…")
                case .pairing, .ready:
                    Text("Pairing…")
                    Text("When your iPhone asks, enter the 6-digit code shown on your Overhead's display.")
                        .font(.plex(.callout))
                        .foregroundStyle(Color.pageSecondary)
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
            Section {
                if scanning && networks.isEmpty {
                    HStack(spacing: 12) {
                        ProgressView()
                        Text("Asking your Overhead for networks…").foregroundStyle(Color.pageSecondary)
                    }
                }
                if !scanOK {
                    Text("Your Overhead's scan failed. Try again, or type the network name.")
                        .foregroundStyle(Color.pageSecondary)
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
                                Text("No password").font(.plex(.caption)).foregroundStyle(Color.pageSecondary)
                            } else if n.security == .unsupported {
                                Text("Not supported").font(.plex(.caption)).foregroundStyle(Color.pageSecondary)
                            } else {
                                Image(systemName: "lock.fill").font(.plex(.caption)).foregroundStyle(Color.pageSecondary)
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
                        Text(otherNetwork ? ssid : "Other network…").foregroundStyle(Color.pageText)
                    }
                }
            } header: {
                SectionLabel("Wi-Fi")
            }
            .plainRows()

            Section {
                Button("Scan again") { Task { await scan() } }
                    .buttonStyle(.underlined)
                    .disabled(scanning)
            }
            .plainRows()

            Section {
                if manualLocation {
                    coordinateField("Latitude", example: "51.4779", text: $manualLat)
                    coordinateField("Longitude", example: "-0.0015", text: $manualLon)
                } else {
                    phoneLocation
                }
                Toggle("Enter coordinates", isOn: $manualLocation)
            } header: {
                SectionLabel("Location")
            } footer: {
                Group {
                    if manualLocation {
                        Text("Decimal degrees; west and south are negative. To find them, drop a pin in Maps and swipe up on it. Your Overhead tracks satellites from here. It's stored on the device only.")
                    } else {
                        Text("Your Overhead tracks satellites from here. It's stored on the device only.")
                    }
                }
                .font(.plex(.footnote))
                .foregroundStyle(Color.pageSecondary)
            }
            .plainRows()

            Section {
                Button("Save to Overhead") { Task { await save() } }
                    .buttonStyle(.primary)
                    .disabled(ssid.isEmpty || passphrase.isEmpty)
                if let formError {
                    Text(formError).foregroundStyle(.red)
                }
            }
            .plainRows()

            Section {
                NavigationLink {
                    DeviceInfoView(info: info)
                } label: {
                    LabeledContent("Device Info", value: info.version)
                }
            }
            .plainRows()
        }
        .pageList()
    }

    private func coordinateField(_ label: String, example: String, text: Binding<String>) -> some View {
        HStack {
            Text(label).frame(width: 96, alignment: .leading)
            TextField(example, text: text)
                .keyboardType(.numbersAndPunctuation)
                .autocorrectionDisabled()
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Color.pageText.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
        }
    }

    @ViewBuilder
    private var phoneLocation: some View {
        switch location.state {
        case .idle:
            Button("Use this iPhone's location") { location.request() }
                .buttonStyle(.underlined)
        case .locating:
            HStack(spacing: 12) {
                ProgressView()
                Text("Finding this iPhone's location…").foregroundStyle(Color.pageSecondary)
            }
        case .found:
            if let s = location.site {
                LabeledContent("This iPhone", value: String(format: "%.4f, %.4f", s.lat, s.lon))
            }
            Button("Update") { location.request() }
                .buttonStyle(.underlined)
        case .denied:
            Text("Location access is off for Overhead. Allow it in Settings, or enter coordinates.")
                .foregroundStyle(Color.pageSecondary)
        case let .failed(why):
            Text("Couldn't get a location (\(why)).").foregroundStyle(Color.pageSecondary)
            Button("Try again") { location.request() }
                .buttonStyle(.underlined)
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
        saved = (ssid, lat, lon)
        job = .testing
        do {
            switch try await central.configure(c) {
            case let .result(r):
                finish(r)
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
                finish(r)
            } else {
                job = .failed("Your Overhead has no result for that attempt. Try saving again.")
            }
        } catch {
            job = .failed(error.localizedDescription)
        }
    }

    /// A saved result closes the job sheet and opens the finish page.
    private func finish(_ r: ConfigureResult) {
        if r == .saved {
            pendingDone = true
            job = nil
        } else {
            job = .finished(r)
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
                        .font(.plex(.footnote))
                        .foregroundStyle(Color.pageSecondary)
                }
                .listRowBackground(Color.pageText.opacity(0.06))
                .disabled(phase.busy)
            }
            .pageList()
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
        .pageSheet()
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
                Text("Testing the network…").font(.plex(.headline, medium: true))
                Text("Your Overhead is joining your Wi-Fi to check it. This takes up to 20 seconds.")
                    .foregroundStyle(Color.pageSecondary)
            case .reconnecting:
                ProgressView().controlSize(.large)
                Text("Reconnecting…").font(.plex(.headline, medium: true))
                Text("The connection dropped while your Overhead tested the network. If your iPhone asks, enter the new code from its display.")
                    .foregroundStyle(Color.pageSecondary)
            case let .finished(r):
                Image(systemName: r == .saved ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 52, weight: .light))
                    .foregroundStyle(r == .saved ? Color.pageText : .red)
                Text(r.message)
                Button(r == .saved ? "Done" : "Back", action: onDone).buttonStyle(.primary).frame(maxWidth: 220)
            case .vanished:
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 52, weight: .light))
                Text("Your Overhead left setup, which it does after saving. If its display shows the radar, you're done.")
                Button("Done", action: onDone).buttonStyle(.primary).frame(maxWidth: 220)
            case let .failed(why):
                Image(systemName: "exclamationmark.triangle").font(.system(size: 52, weight: .light))
                Text(why)
                Button("Back", action: onDone).buttonStyle(.primary).frame(maxWidth: 220)
            }
            Spacer()
        }
        .multilineTextAlignment(.center)
        .padding(32)
        .presentationDetents([.medium])
        .pageSheet()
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
                    .font(.plex(.footnote))
                    .foregroundStyle(Color.pageSecondary)
            }
            .plainRows()
        }
        .pageList()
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

/// The finish page after a save: what happens next on the device.
private struct DoneView: View {
    let ssid: String
    let lat: Double
    let lon: Double
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 52, weight: .light))
                        .accessibilityHidden(true)
                    Text("Your Overhead is set up")
                        .font(.plex(.title, medium: true))
                    Text("It's restarting on \(ssid). In about a minute the display shows the radar for the sky above \(String(format: "%.4f, %.4f", lat, lon)).")
                        .foregroundStyle(Color.pageSecondary)
                    VStack(alignment: .leading, spacing: 20) {
                        item("dial.low", "Press the knob", "Shows network, version and data age.")
                        item("house", "Moving house?", "Hold the knob while plugging it in to set up again.")
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 28)
                .padding(.top, 72)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button("Done", action: onDone)
                .buttonStyle(.primary)
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
        }
        .background(Color.pageBackground)
        .themed()
    }

    private func item(_ symbol: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .light))
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.plex(.body, medium: true))
                Text(detail).font(.plex(.subheadline)).foregroundStyle(Color.pageSecondary)
            }
        }
    }
}
