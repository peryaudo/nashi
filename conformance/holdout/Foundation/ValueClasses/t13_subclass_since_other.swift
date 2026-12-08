// SPDX-License-Identifier: Apache-2.0
// T13: a subclass overriding timeIntervalSinceReferenceDate: timeIntervalSince(_:) the date -6.
import Foundation
import ProbeKit

/// A subclass of the probe: one stored interval and the two overrides the page asks for.
private final class ProbeDate: NSDate, @unchecked Sendable {
    private let stored: TimeInterval
    required override init(timeIntervalSinceReferenceDate ti: TimeInterval) {
        stored = ti
        super.init(timeIntervalSinceReferenceDate: ti)
    }
    required init?(coder: NSCoder) {
        stored = 0
        super.init(timeIntervalSinceReferenceDate: 0)
    }
    override var timeIntervalSinceReferenceDate: TimeInterval { stored }
}

func probe_Foundation_ValueClasses_t13_subclass_since_other(_ r: Recorder) {
    let s = ProbeDate(timeIntervalSinceReferenceDate: 2.5)
    r.record("value", s.timeIntervalSince(Date(timeIntervalSinceReferenceDate: -6)))
}
