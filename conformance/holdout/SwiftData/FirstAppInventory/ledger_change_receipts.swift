// SPDX-License-Identifier: Apache-2.0
import Foundation
import Observation
import SwiftData
import ProbeKit

@Model
private final class ReceiptEntry {
    @Transient var beforeCount = 0
    @Transient var afterCount = 0
    @Transient var proposed = -1
    @Transient var previous = -1

    var quantity: Int = 21 {
        willSet {
            beforeCount += 1
            proposed = newValue
        }
        didSet {
            afterCount += 1
            previous = oldValue
        }
    }

    init() {}
}

private final class ReceiptCounter: @unchecked Sendable {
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
func probe_SwiftData_FirstAppInventory_ledger_change_receipts(_ r: Recorder) {
    let entry = ReceiptEntry()
    let callbacks = ReceiptCounter()
    withObservationTracking {
        _ = entry.quantity
    } onChange: {
        callbacks.increment()
    }

    entry.quantity = 8
    r.record("callbacks", callbacks.value)
    r.record("willSetCount", entry.beforeCount)
    r.record("didSetCount", entry.afterCount)
    r.record("proposedValue", entry.proposed)
    r.record("previousValue", entry.previous)
    r.record("value", entry.quantity)
}
