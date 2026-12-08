// SPDX-License-Identifier: Apache-2.0
// T13: a subclass overriding timeIntervalSinceReferenceDate: compare(_:) against an equal plain date.
import Foundation
import ProbeKit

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

func probe_Foundation_ValueClasses_t13_subclass_compare_other(_ r: Recorder) {
    let s = ProbeDate(timeIntervalSinceReferenceDate: 8)
    r.record("result", s.compare(Date(timeIntervalSinceReferenceDate: 8)).rawValue)
}
