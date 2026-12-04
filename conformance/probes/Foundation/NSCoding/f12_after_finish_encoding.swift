// SPDX-License-Identifier: Apache-2.0
// F12: encode(1, forKey: "late") after finishEncoding(), then encodedData: whether the late key is
// in $top. May end the process.
import Foundation
import ProbeKit

/// The dictionary under `$top` of an archive, or nil.
private func topScope(_ data: Data) -> [String: Any]? {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any] else { return nil }
    return top["$top"] as? [String: Any]
}

func probe_Foundation_NSCoding_f12_after_finish_encoding(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(Int(0), forKey: "early")
    archiver.finishEncoding()
    archiver.encode(Int(1), forKey: "late")
    let data = archiver.encodedData
    r.record("top_keys", topScope(data)?.keys.sorted())
}
