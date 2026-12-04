// SPDX-License-Identifier: Apache-2.0
// F8: as the public probe f8_policies, on an archive of one string: decodingFailurePolicy of
// unarchivers from init(forReadingFrom:) and init(forReadingWith:).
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

private func policyName(_ policy: NSCoder.DecodingFailurePolicy) -> String {
    switch policy {
    case .raiseException: return "raiseException"
    case .setErrorAndReturn: return "setErrorAndReturn"
    @unknown default: return "rawValue \(policy.rawValue)"
    }
}

func probe_Foundation_NSCoding_f8_policies_other(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(NSString(string: "s"), forKey: "y") }
    r.record("for_reading_from", reader(data).map { policyName($0.decodingFailurePolicy) })
    r.record("for_reading_with", policyName(NSKeyedUnarchiver(forReadingWith: data).decodingFailurePolicy))
}
