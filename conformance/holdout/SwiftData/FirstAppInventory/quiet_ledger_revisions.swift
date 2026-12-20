// SPDX-License-Identifier: Apache-2.0
import Foundation
import Observation
import SwiftData
import ProbeKit

@Model
private final class LedgerEntry {
    var amount: Int = 12
    @Transient var estimate: Int = 45

    init() {}
}

private final class LedgerCounter: @unchecked Sendable {
    private let lock = NSLock()
    private var count = 0

    func increment() {
        lock.withLock { count += 1 }
    }

    var value: Int {
        lock.withLock { count }
    }
}

@MainActor
func probe_SwiftData_FirstAppInventory_quiet_ledger_revisions(_ r: Recorder) {
    let changed = LedgerEntry()
    let changedCount = LedgerCounter()
    withObservationTracking {
        _ = changed.amount
    } onChange: {
        changedCount.increment()
    }
    changed.amount = 29
    r.record("changed", changedCount.value)

    let equal = LedgerEntry()
    let equalCount = LedgerCounter()
    withObservationTracking {
        _ = equal.amount
    } onChange: {
        equalCount.increment()
    }
    equal.amount = 12
    r.record("equal", equalCount.value)

    let transient = LedgerEntry()
    let transientCount = LedgerCounter()
    withObservationTracking {
        _ = transient.estimate
    } onChange: {
        transientCount.increment()
    }
    transient.estimate = 67
    r.record("transient", transientCount.value)
}
