// SPDX-License-Identifier: Apache-2.0
// P7: as the public probe p7_integer_as_double, with the Ints 30 and 40: under
// setErrorAndReturn, decodeDouble(forKey:) of the first, then decodeInteger(forKey:) of the
// second: the values and error after each. May end the process.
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

private func policyName(_ policy: NSCoder.DecodingFailurePolicy) -> String {
    switch policy {
    case .raiseException: return "raiseException"
    case .setErrorAndReturn: return "setErrorAndReturn"
    @unknown default: return "rawValue \(policy.rawValue)"
    }
}

func probe_Foundation_NSCoding_p7_integer_as_double_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int(30), forKey: "three")
        a.encode(Int(40), forKey: "four")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("policy", policyName(u.decodingFailurePolicy))
    let first = u.decodeDouble(forKey: "three")
    r.record("first_value", numberText(first))
    r.record("error_after_first", errorInfo(u.error))
    let second = u.decodeInteger(forKey: "four")
    r.record("second_value", second)
    r.record("error_after_second", errorInfo(u.error))
}
