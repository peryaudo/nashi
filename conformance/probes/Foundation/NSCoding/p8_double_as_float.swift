// SPDX-License-Identifier: Apache-2.0
// P8: under setErrorAndReturn, Double(1e300) read with decodeFloat(forKey:): the value, error, and
// a later decodeInteger of a key holding 4. May end the process.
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

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// A floating-point value as text, so that NaN, the infinities and negative zero are kept.
private func numberText(_ value: Double) -> String {
    if value.isNaN { return "nan" }
    if value == .infinity { return "inf" }
    if value == -.infinity { return "-inf" }
    if value == 0 && value.sign == .minus { return "-0" }
    return "\(value)"
}

func probe_Foundation_NSCoding_p8_double_as_float(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(1e300, forKey: "big")
        a.encode(Int(4), forKey: "four")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let value = u.decodeFloat(forKey: "big")
    r.record("value", numberText(Double(value)))
    r.record("error", errorInfo(u.error))
    r.record("later", u.decodeInteger(forKey: "four"))
}
