// SPDX-License-Identifier: Apache-2.0
// P10: keys of unusual form, each alone in an archive with an Int: the value read back with the
// same key and containsValue for it.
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

func probe_Foundation_NSCoding_p10_unusual_keys(_ r: Recorder) {
    let keys = ["", "$x", "$", "$version", "root", "a.b", "\u{E9}", "e\u{301}"]
    var out: [[Any]] = []
    for (index, key) in keys.enumerated() {
        let data = keyedArchive { a in a.encode(index + 10, forKey: key) }
        let u = reader(data)
        out.append([key, (u?.decodeInteger(forKey: key)) as Any, (u?.containsValue(forKey: key)) as Any])
    }
    r.record("key_value_contains", out)
}
