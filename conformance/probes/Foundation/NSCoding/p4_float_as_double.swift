// SPDX-License-Identifier: Apache-2.0
// P4: Float(0.1) read with decodeDouble(forKey:): Double(Float(0.1)) or 0.1.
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

func probe_Foundation_NSCoding_p4_float_as_double(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Float(0.1), forKey: "f")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let value = u.decodeDouble(forKey: "f")
    r.record("value_text", numberText(value))
    r.record("equals_widened_float", value == Double(Float(0.1)))
    r.record("equals_double_literal", value == 0.1)
}
