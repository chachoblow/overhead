import Foundation
import Observation
import OverheadSetupKit

/// The Overheads this iPhone has set up, kept in UserDefaults so the app
/// reopens on them instead of searching. On the phone only; no password.
@Observable
final class DeviceMemory {
    private static let key = "setUpDevices"
    private let defaults: UserDefaults

    private(set) var list: SetUpDevices {
        didSet { defaults.set(list.encoded(), forKey: Self.key) }
    }

    var devices: [SetUpDevice] { list.all }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        list = SetUpDevices.decoded(defaults.data(forKey: Self.key))
    }

    func record(_ device: SetUpDevice) { list.record(device) }
    func remove(_ name: String) { list.remove(name) }
}
