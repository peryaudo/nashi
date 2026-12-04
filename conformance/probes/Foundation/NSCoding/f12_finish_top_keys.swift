// SPDX-License-Identifier: Apache-2.0
// F12: encode(0, forKey: "early"), finishEncoding(), then encodedData: the keys of $top, one step
// short of an encode after finishEncoding(), which ended the process.
import Foundation
import ProbeKit

/// The dictionary under `$top` of an archive, or nil.
private func topScope(_ data: Data) -> [String: Any]? {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any] else { return nil }
    return top["$top"] as? [String: Any]
}

func probe_Foundation_NSCoding_f12_finish_top_keys(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(0), forKey: "early")
    archiver.finishEncoding()
    let data = archiver.encodedData
    r.record("top_keys", topScope(data)?.keys.sorted())
}
