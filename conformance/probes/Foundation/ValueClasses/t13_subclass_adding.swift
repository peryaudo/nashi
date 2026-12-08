// SPDX-License-Identifier: Apache-2.0
// T13: a subclass overriding timeIntervalSinceReferenceDate: addingTimeInterval(5): the interval, and whether the result is of the subclass.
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

func probe_Foundation_ValueClasses_t13_subclass_adding(_ r: Recorder) {
    let s = ProbeDate(timeIntervalSinceReferenceDate: 10)
    let x: Any = s.addingTimeInterval(5)
    r.record("value", (x as? NSDate)?.timeIntervalSinceReferenceDate ?? (x as? Date)?.timeIntervalSinceReferenceDate)
    r.record("is_subclass", x is ProbeDate)
}
