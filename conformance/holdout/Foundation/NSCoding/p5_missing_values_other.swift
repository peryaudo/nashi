// SPDX-License-Identifier: Apache-2.0
// P5: as the public probe p5_missing_values, with the missing key "gone" beside a key "y" holding
// true.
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

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_p5_missing_values_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(true, forKey: "y")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("bool", u.decodeBool(forKey: "gone"))
    r.record("integer", u.decodeInteger(forKey: "gone"))
    r.record("cint", u.decodeCInt(forKey: "gone"))
    r.record("int32", u.decodeInt32(forKey: "gone"))
    r.record("int64", u.decodeInt64(forKey: "gone"))
    r.record("float", numberText(Double(u.decodeFloat(forKey: "gone"))))
    r.record("double", numberText(u.decodeDouble(forKey: "gone")))
    r.record("error", errorInfo(u.error))
}
