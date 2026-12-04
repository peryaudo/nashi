// SPDX-License-Identifier: Apache-2.0
// P4: Double 0.1 and 1e30 read with decodeFloat(forKey:), recorded as Double(Float).
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

/// A floating-point value as text, so that NaN, the infinities and negative zero are kept.
private func numberText(_ value: Double) -> String {
    if value.isNaN { return "nan" }
    if value == .infinity { return "inf" }
    if value == -.infinity { return "-inf" }
    if value == 0 && value.sign == .minus { return "-0" }
    return "\(value)"
}

func probe_Foundation_NSCoding_p4_double_as_float(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(0.1, forKey: "d")
        a.encode(1e30, forKey: "big")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let small = u.decodeFloat(forKey: "d")
    let big = u.decodeFloat(forKey: "big")
    r.record("d_text", numberText(Double(small)))
    r.record("d_equals_float", small == Float(0.1))
    r.record("big_text", numberText(Double(big)))
    r.record("big_equals_float", big == Float(1e30))
}
