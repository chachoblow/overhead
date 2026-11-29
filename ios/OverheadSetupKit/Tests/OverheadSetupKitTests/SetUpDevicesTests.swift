import Foundation
import Testing
@testable import OverheadSetupKit

private func device(_ name: String, _ ssid: String, peripheral: UUID? = nil, at t: TimeInterval = 0) -> SetUpDevice {
    SetUpDevice(name: name, peripheral: peripheral, ssid: ssid, lat: 51.5, lon: -0.1, date: Date(timeIntervalSince1970: t))
}

@Test func settingUpAgainReplacesTheRecord() {
    var list = SetUpDevices()
    list.record(device("OVERHEAD-1A2B", "home", at: 1))
    list.record(device("OVERHEAD-3C4D", "studio", at: 2))
    list.record(device("OVERHEAD-1A2B", "new-home", at: 3))
    #expect(list.all.map(\.name) == ["OVERHEAD-1A2B", "OVERHEAD-3C4D"])
    #expect(list.all[0].ssid == "new-home")
}

@Test func samePeripheralCountsAsTheSameDevice() {
    let id = UUID()
    var list = SetUpDevices()
    list.record(device("OVERHEAD-1A2B", "home", peripheral: id))
    list.record(device("OVERHEAD-9999", "home", peripheral: id))
    #expect(list.all.count == 1)
}

@Test func removeAndRoundTrip() {
    var list = SetUpDevices()
    list.record(device("OVERHEAD-1A2B", "home"))
    list.record(device("OVERHEAD-3C4D", "studio"))
    list.remove("OVERHEAD-1A2B")
    #expect(SetUpDevices.decoded(list.encoded()) == list)
    #expect(list.all.map(\.name) == ["OVERHEAD-3C4D"])
}

@Test func badDataIsEmpty() {
    #expect(SetUpDevices.decoded(nil).all.isEmpty)
    #expect(SetUpDevices.decoded(Data("nope".utf8)).all.isEmpty)
}
