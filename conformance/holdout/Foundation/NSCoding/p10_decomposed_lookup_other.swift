// SPDX-License-Identifier: Apache-2.0
// P10: as the public probe p10_decomposed_lookup, with the archive holding only the precomposed
// key and the decomposed key looked up.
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

func probe_Foundation_NSCoding_p10_decomposed_lookup_other(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(Int(7), forKey: "\u{E9}") }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("decomposed_value", u.decodeInteger(forKey: "e\u{301}"))
    r.record("decomposed_contains", u.containsValue(forKey: "e\u{301}"))
}
