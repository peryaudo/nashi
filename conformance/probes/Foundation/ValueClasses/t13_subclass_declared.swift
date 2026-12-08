// SPDX-License-Identifier: Apache-2.0
// T13: the subclass of the probe is declared and is a subclass of NSDate; no object of it is made.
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

func probe_Foundation_ValueClasses_t13_subclass_declared(_ r: Recorder) {
    r.record("is_subclass", ProbeDate.isSubclass(of: NSDate.self))
}
