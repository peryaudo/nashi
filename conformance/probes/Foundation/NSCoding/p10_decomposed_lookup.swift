// SPDX-License-Identifier: Apache-2.0
// P10: decodeInteger(forKey:) and containsValue with the precomposed key of an archive that holds
// only the decomposed key.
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

func probe_Foundation_NSCoding_p10_decomposed_lookup(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int(7), forKey: "e\u{301}")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("precomposed_value", u.decodeInteger(forKey: "\u{E9}"))
    r.record("precomposed_contains", u.containsValue(forKey: "\u{E9}"))
}
