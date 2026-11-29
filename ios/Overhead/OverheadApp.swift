import OverheadSetupKit
import SwiftUI

@main
struct OverheadApp: App {
    @State private var central = SetupCentral()
    @State private var location = LocationProvider()
    @State private var memory = DeviceMemory()
    @AppStorage("welcomeSeen") private var welcomeSeen = false

    init() {
        Theme.install()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if welcomeSeen || !memory.devices.isEmpty {
                    DeviceListView()
                } else {
                    WelcomeView { welcomeSeen = true }
                }
            }
            .environment(central)
            .environment(location)
            .environment(memory)
            .themed()
        }
    }
}
