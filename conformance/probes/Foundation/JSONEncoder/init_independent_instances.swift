// SPDX-License-Identifier: Apache-2.0
// Two encoders do not share settings.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_init_independent_instances(_ r: Recorder) {
    let a = JSONEncoder()
    let b = JSONEncoder()
    a.outputFormatting = .prettyPrinted
    a.dateEncodingStrategy = .iso8601
    var otherDateIsDeferred = false
    if case .deferredToDate = b.dateEncodingStrategy { otherDateIsDeferred = true }
    r.record("otherIsEmpty", b.outputFormatting.isEmpty)
    r.record("otherDateIsDeferredToDate", otherDateIsDeferred)
}
