// SPDX-License-Identifier: Apache-2.0
// Y14: a binary archive of the date interval -.infinity decoded with unarchivedObject(ofClass: NSDate.self).
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// A number as text where it is not finite or is negative zero, else as a Double.
private func number(_ d: Double) -> Any {
    if d.isNaN { return "nan" }
    if d.isInfinite { return d < 0 ? "-inf" : "inf" }
    if d == 0 && d.sign == .minus { return "-0" }
    return "\(d)"
}

func probe_Foundation_NSCoding_y14_decode_minus_infinity(_ r: Recorder) {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: NSDate(timeIntervalSinceReferenceDate: -.infinity), requiringSecureCoding: true) else {
        r.record("archived", false)
        return
    }
    var threw = false
    var caught: (any Error)? = nil
    var result: NSDate? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSDate.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("interval", result.map { number($0.timeIntervalSinceReferenceDate) })
}
