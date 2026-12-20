// SPDX-License-Identifier: Apache-2.0
import Foundation
import Observation
import SwiftData
import ProbeKit

@Model
private final class ObservationModel {
    var title: String = "original"
    @Transient var draft: String = "original"

    init() {}
}

private final class CallbackCounter: @unchecked Sendable {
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
func probe_SwiftData_FirstAppInventory_model_observation_notifications(_ r: Recorder) {
    let changed = ObservationModel()
    let changedCount = CallbackCounter()
    withObservationTracking {
        _ = changed.title
    } onChange: {
        changedCount.increment()
    }
    changed.title = "updated"
    r.record("changed", changedCount.value)

    let equal = ObservationModel()
    let equalCount = CallbackCounter()
    withObservationTracking {
        _ = equal.title
    } onChange: {
        equalCount.increment()
    }
    equal.title = "original"
    r.record("equal", equalCount.value)

    let transient = ObservationModel()
    let transientCount = CallbackCounter()
    withObservationTracking {
        _ = transient.draft
    } onChange: {
        transientCount.increment()
    }
    transient.draft = "updated"
    r.record("transient", transientCount.value)
}
