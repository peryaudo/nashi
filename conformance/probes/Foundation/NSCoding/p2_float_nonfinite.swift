// SPDX-License-Identifier: Apache-2.0
// P2: Float NaN and infinity read back with decodeFloat(forKey:), as text.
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

func probe_Foundation_NSCoding_p2_float_nonfinite(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Float.nan, forKey: "nan")
        a.encode(Float.infinity, forKey: "inf")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    for key in ["nan", "inf"] {
        r.record(key, numberText(Double(u.decodeFloat(forKey: key))))
    }
}
