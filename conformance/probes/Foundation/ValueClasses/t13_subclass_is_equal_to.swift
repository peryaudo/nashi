// SPDX-License-Identifier: Apache-2.0
// T13: a subclass overriding timeIntervalSinceReferenceDate: isEqual(to:) against a plain date of the same interval.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

/// A subclass of the probe: one stored interval and the two overrides the page asks for; its
/// initializers end in NSDate.init(), not in the abstract init(timeIntervalSinceReferenceDate:).
private final class ProbeDate: NSDate, @unchecked Sendable {
    private let stored: TimeInterval
    required override init(timeIntervalSinceReferenceDate ti: TimeInterval) {
        stored = ti
        super.init()
    }
    required init?(coder: NSCoder) {
        stored = 0
        super.init()
    }
    override var timeIntervalSinceReferenceDate: TimeInterval { stored }
}

func probe_Foundation_ValueClasses_t13_subclass_is_equal_to(_ r: Recorder) {
    let s = ProbeDate(timeIntervalSinceReferenceDate: 10)
    r.record("equal", s.isEqual(to: Date(timeIntervalSinceReferenceDate: 10)))
    r.record("plain_equal", nd(10).isEqual(s))
}
