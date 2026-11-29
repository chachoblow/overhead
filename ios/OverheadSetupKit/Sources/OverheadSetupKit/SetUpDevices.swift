import Foundation

/// An Overhead this iPhone has set up: what was sent, kept on the phone only
/// (never the Wi-Fi password). Matched by advertised name, which comes from
/// the device's MAC and so is stable; the peripheral identifier is kept as
/// a second key since iOS can reissue it.
public struct SetUpDevice: Codable, Identifiable, Hashable, Sendable {
    public var name: String
    public var peripheral: UUID?
    public var ssid: String
    public var lat: Double
    public var lon: Double
    public var date: Date

    public var id: String { name }

    public init(name: String, peripheral: UUID?, ssid: String, lat: Double, lon: Double, date: Date) {
        self.name = name
        self.peripheral = peripheral
        self.ssid = ssid
        self.lat = lat
        self.lon = lon
        self.date = date
    }

    func isSame(as other: SetUpDevice) -> Bool {
        name == other.name || (peripheral != nil && peripheral == other.peripheral)
    }
}

/// The remembered devices, most recently set up first.
public struct SetUpDevices: Codable, Equatable, Sendable {
    public private(set) var all: [SetUpDevice]

    public init(_ all: [SetUpDevice] = []) { self.all = all }

    /// Adds `device`, replacing an earlier record of the same device.
    public mutating func record(_ device: SetUpDevice) {
        all.removeAll { $0.isSame(as: device) }
        all.insert(device, at: 0)
    }

    public mutating func remove(_ name: String) {
        all.removeAll { $0.name == name }
    }

    public func encoded() -> Data { (try? JSONEncoder().encode(self)) ?? Data() }

    /// Unreadable or missing data is an empty list, never a crash.
    public static func decoded(_ data: Data?) -> SetUpDevices {
        guard let data, let list = try? JSONDecoder().decode(SetUpDevices.self, from: data) else { return SetUpDevices() }
        return list
    }
}
