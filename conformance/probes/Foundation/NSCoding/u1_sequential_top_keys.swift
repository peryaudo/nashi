// SPDX-License-Identifier: Apache-2.0
// U1: the sorted keys of $top after a sequential object, sequential data and a keyed Int (the keys
// the sequential values got).
import Foundation
import ProbeKit

/// The dictionary under `$top` of an archive, or nil.
private func topScope(_ data: Data) -> [String: Any]? {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any] else { return nil }
    return top["$top"] as? [String: Any]
}

func probe_Foundation_NSCoding_u1_sequential_top_keys(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(NSString(string: "x") as Any?)
    archiver.encode(Data([1, 2]))
    archiver.encode(Int(9), forKey: "k")
    archiver.finishEncoding()
    let data = archiver.encodedData
    r.record("top_keys", topScope(data)?.keys.sorted())
}
