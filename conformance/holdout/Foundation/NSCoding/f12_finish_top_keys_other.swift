// SPDX-License-Identifier: Apache-2.0
// F12: as the public probe f12_finish_top_keys, with two keys encoded and a non-secure archiver.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_f12_finish_top_keys_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(Int(1), forKey: "b")
    archiver.encode(true, forKey: "a")
    archiver.finishEncoding()
    var keys: [String]? = nil
    if let plist = try? PropertyListSerialization.propertyList(from: archiver.encodedData, options: [], format: nil),
       let top = (plist as? [String: Any])?["$top"] as? [String: Any] {
        keys = top.keys.sorted()
    }
    r.record("top_keys", keys)
}
