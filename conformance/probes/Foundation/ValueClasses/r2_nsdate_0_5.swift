// SPDX-License-Identifier: Apache-2.0
// R2: an NSDate of 0.5 through a secure keyed archive: the interval, exactly.
import Foundation
import ProbeKit

/// Archives an object with secure coding and unarchives it as the given class.
private func roundTrip<T: NSObject & NSSecureCoding>(_ o: T, _ type: T.Type) -> T? {
    guard let a = try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) else { return nil }
    return try? NSKeyedUnarchiver.unarchivedObject(ofClass: type, from: a)
}

func probe_Foundation_ValueClasses_r2_nsdate_0_5(_ r: Recorder) {
    let back = roundTrip(NSDate(timeIntervalSinceReferenceDate: 0.5), NSDate.self)
    r.record("value", back?.timeIntervalSinceReferenceDate)
    r.record("exact", back?.timeIntervalSinceReferenceDate == 0.5)
}
