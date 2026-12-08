// SPDX-License-Identifier: Apache-2.0
// T13: a subclass overriding timeIntervalSinceReferenceDate: description against that of a plain date of the same interval.
import Foundation
import ProbeKit

/// An NSDate of an interval since the reference date.
private func nd(_ t: Double) -> NSDate { NSDate(timeIntervalSinceReferenceDate: t) }

/// Runs body with NSTimeZone.default set to Asia/Tokyo and restores the earlier zone after it.
private func inTokyo(_ r: Recorder, _ body: () -> Void) {
    guard let zone = TimeZone(identifier: "Asia/Tokyo") else {
        r.record("zone", "missing")
        return
    }
    let saved = NSTimeZone.default
    NSTimeZone.default = zone
    body()
    NSTimeZone.default = saved
}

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

func probe_Foundation_ValueClasses_t13_subclass_description(_ r: Recorder) {
    inTokyo(r) {
        let s = ProbeDate(timeIntervalSinceReferenceDate: 10)
        r.record("equal_to_plain", s.description == nd(10).description)
        r.record("description", s.description)
    }
}
