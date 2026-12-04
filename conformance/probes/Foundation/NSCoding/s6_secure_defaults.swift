// SPDX-License-Identifier: Apache-2.0
// S6: requiresSecureCoding of an unarchiver from init(forReadingFrom:) and of one from
// init(forReadingWith:).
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

func probe_Foundation_NSCoding_s6_secure_defaults(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(Int(1), forKey: "x") }
    r.record("for_reading_from", reader(data)?.requiresSecureCoding)
    r.record("for_reading_with", NSKeyedUnarchiver(forReadingWith: data).requiresSecureCoding)
}
