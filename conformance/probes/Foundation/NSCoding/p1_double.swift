// SPDX-License-Identifier: Apache-2.0
// P1: Double 0.1, -0.0, greatestFiniteMagnitude and leastNonzeroMagnitude read with
// decodeDouble(forKey:), as text.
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

func probe_Foundation_NSCoding_p1_double(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(0.1, forKey: "a")
        a.encode(-0.0, forKey: "nz")
        a.encode(Double.greatestFiniteMagnitude, forKey: "big")
        a.encode(Double.leastNonzeroMagnitude, forKey: "small")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    for key in ["a", "nz", "big", "small"] {
        r.record(key, numberText(u.decodeDouble(forKey: key)))
    }
}
