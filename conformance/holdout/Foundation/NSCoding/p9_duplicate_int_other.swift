// SPDX-License-Identifier: Apache-2.0
// P9: as the public probe p9_duplicate_int, with Int 30 then 40 under "j".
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

/// The dictionary under `$top` of an archive, or nil.
private func topScope(_ data: Data) -> [String: Any]? {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any] else { return nil }
    return top["$top"] as? [String: Any]
}

func probe_Foundation_NSCoding_p9_duplicate_int_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int(30), forKey: "j")
        a.encode(Int(40), forKey: "j")
    }
    r.record("top_key_count", topScope(data)?.count)
    let u = reader(data)
    r.record("opened", u != nil)
    r.record("j", u?.decodeInteger(forKey: "j"))
}
