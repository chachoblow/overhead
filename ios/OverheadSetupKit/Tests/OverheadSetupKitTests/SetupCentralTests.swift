import CoreBluetooth
import Foundation
import Testing
@testable import OverheadSetupKit

// A subscribe needs a passkey-paired link: the errors iOS gives when pairing
// didn't finish (cancelled prompt, wrong code) send the app back to the list.

@Test func unfinishedPairingIsCancelled() {
    let pairing: [NSError] = [
        NSError(domain: CBATTErrorDomain, code: CBATTError.insufficientAuthentication.rawValue),
        NSError(domain: CBATTErrorDomain, code: CBATTError.insufficientEncryption.rawValue),
        NSError(domain: CBATTErrorDomain, code: CBATTError.insufficientEncryptionKeySize.rawValue),
        NSError(domain: CBErrorDomain, code: CBError.peerRemovedPairingInformation.rawValue),
        NSError(domain: CBErrorDomain, code: CBError.encryptionTimedOut.rawValue),
        NSError(domain: CBErrorDomain, code: CBError.peripheralDisconnected.rawValue),
    ]
    for e in pairing {
        #expect(SetupCentral.subscribeError(e) == .pairingCancelled)
    }
}

@Test func otherSubscribeErrorsStayFailures() {
    let other = NSError(domain: CBATTErrorDomain, code: CBATTError.attributeNotFound.rawValue)
    guard case .pairingFailed = SetupCentral.subscribeError(other) else {
        Issue.record("attributeNotFound should stay a pairing failure")
        return
    }
    let unrelated = NSError(domain: NSPOSIXErrorDomain, code: 1)
    guard case .pairingFailed = SetupCentral.subscribeError(unrelated) else {
        Issue.record("an unrelated error should stay a pairing failure")
        return
    }
}

// After a link loss during `Testing` the app waits for the device to advertise
// again; giving up early reads as "saved and left setup" (0087).

@Test func reconnectWaitOutlastsTheDevice() {
    #expect(SetupCentral.reconnectTimeout >= SetupCentral.deviceReturnMax * 1.5)
    #expect(SetupCentral.resultTimeout > SetupCentral.deviceTestMax)
}
