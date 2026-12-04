// SPDX-License-Identifier: Apache-2.0
// P5: containsValue(forKey:) of a present key "x" and of a missing key.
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

func probe_Foundation_NSCoding_p5_contains_value(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int(1), forKey: "x")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("x", u.containsValue(forKey: "x"))
    r.record("absent", u.containsValue(forKey: "absent"))
}
