// SPDX-License-Identifier: Apache-2.0
// P10: the sorted keys of $top of an archive holding one Int under "", "$x", "$" or "$version"
// (how a $ key is written).
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

/// The dictionary under `$top` of an archive, or nil.
private func topScope(_ data: Data) -> [String: Any]? {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any] else { return nil }
    return top["$top"] as? [String: Any]
}

func probe_Foundation_NSCoding_p10_dollar_keys_top(_ r: Recorder) {
    let keys = ["", "$x", "$", "$version"]
    var out: [[Any]] = []
    for key in keys {
        let data = keyedArchive { a in a.encode(Int(1), forKey: key) }
        out.append([key, (topScope(data)?.keys.sorted()) as Any])
    }
    r.record("key_top_keys", out)
}
