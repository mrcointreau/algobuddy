import Foundation
import Testing

@testable import AlgobuddyCore

@Suite("Poll failure")
struct PollFailureTests {
    let address = try! AlgorandAddress(
        "3XBSYFKN4BT5HYBJ7V6VVJUYHYUVD5P7CAR77ZMCJSCK4LHLZLHDLYN2WQ")
    let other = ChainPollerTests.filledAddress(0x11)

    func alert(_ id: AlertID, address: AlgorandAddress? = nil) -> HealthAlert {
        HealthAlert(id: id, address: address, severity: .warning, title: "", body: "")
    }

    @Test("an account fetch failure is stated by the watch's outage alert")
    func statedByWatchAlert() {
        let failure = PollFailure(stage: .account, message: "offline")
        let alerts = [alert(.chainSourceUnreachable)]
        #expect(failure.isStated(by: alerts, for: nil))
        #expect(failure.isStated(by: alerts, for: address))
    }

    @Test("an account fetch failure is stated by its own account's alert only")
    func statedByOwnAccountAlert() {
        let failure = PollFailure(stage: .account, message: "503")
        let alerts = [alert(.accountDataUnavailable, address: address)]
        #expect(failure.isStated(by: alerts, for: address))
        #expect(!failure.isStated(by: alerts, for: other))
        #expect(!failure.isStated(by: alerts, for: nil))
    }

    @Test("other alerts and an empty list state nothing")
    func notStated() {
        let failure = PollFailure(stage: .account, message: "offline")
        #expect(!failure.isStated(by: [], for: nil))
        #expect(!failure.isStated(by: [alert(.accountOffline, address: address)], for: address))
    }

    @Test("the shared stages and the rewards query have no alert to state them")
    func otherStages() {
        let alerts = [
            alert(.chainSourceUnreachable), alert(.accountDataUnavailable, address: address),
        ]
        for stage in [PollFailure.Stage.supply, .challengeSeed, .rewards] {
            let failure = PollFailure(stage: stage, message: "503")
            #expect(!failure.isStated(by: alerts, for: address))
            #expect(!failure.isStated(by: alerts, for: nil))
        }
    }
}
