// SPDX-License-Identifier: Apache-2.0
// R2: an NSDate of -1234.000001 through a secure keyed archive: the interval, exactly.
import Foundation
import ProbeKit

/// Archives an object with secure coding and unarchives it as the given class.
private func roundTrip<T: NSObject & NSSecureCoding>(_ o: T, _ type: T.Type) -> T? {
    guard let a = try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) else { return nil }
    return try? NSKeyedUnarchiver.unarchivedObject(ofClass: type, from: a)
}

func probe_Foundation_ValueClasses_r2_nsdate_minus_1234_other(_ r: Recorder) {
    let back = roundTrip(NSDate(timeIntervalSinceReferenceDate: -1234.000001), NSDate.self)
    r.record("value", back?.timeIntervalSinceReferenceDate)
    r.record("exact", back?.timeIntervalSinceReferenceDate == -1234.000001)
}
