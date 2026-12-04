// SPDX-License-Identifier: Apache-2.0
// P4: as the public probe p4_double_as_float, with 0.3 and -2e20.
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

func probe_Foundation_NSCoding_p4_double_as_float_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(0.3, forKey: "d")
        a.encode(-2e20, forKey: "big")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let small = u.decodeFloat(forKey: "d")
    let big = u.decodeFloat(forKey: "big")
    r.record("d_text", numberText(Double(small)))
    r.record("d_equals_float", small == Float(0.3))
    r.record("big_text", numberText(Double(big)))
    r.record("big_equals_float", big == Float(-2e20))
}
