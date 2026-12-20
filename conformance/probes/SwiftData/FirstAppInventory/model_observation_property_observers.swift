// SPDX-License-Identifier: Apache-2.0
import Foundation
import Observation
import SwiftData
import ProbeKit

@Model
private final class ObservedPropertyModel {
    @Transient var willSetCount = 0
    @Transient var didSetCount = 0
    @Transient var proposedValue = -1
    @Transient var previousValue = -1

    var amount: Int = 4 {
        willSet {
            willSetCount += 1
            proposedValue = newValue
        }
        didSet {
            didSetCount += 1
            previousValue = oldValue
        }
    }

    init() {}
}

private final class PropertyCallbackCounter: @unchecked Sendable {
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
func probe_SwiftData_FirstAppInventory_model_observation_property_observers(_ r: Recorder) {
    let model = ObservedPropertyModel()
    let callbacks = PropertyCallbackCounter()
    withObservationTracking {
        _ = model.amount
    } onChange: {
        callbacks.increment()
    }

    model.amount = 9
    r.record("callbacks", callbacks.value)
    r.record("willSetCount", model.willSetCount)
    r.record("didSetCount", model.didSetCount)
    r.record("proposedValue", model.proposedValue)
    r.record("previousValue", model.previousValue)
    r.record("value", model.amount)
}
