// SPDX-License-Identifier: Apache-2.0
// U2: the sorted keys of $top after encodeValue(ofObjCType:at:) of an Int32 and of a Double.
import Foundation
import ProbeKit

/// The dictionary under `$top` of an archive, or nil.
private func topScope(_ data: Data) -> [String: Any]? {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any] else { return nil }
    return top["$top"] as? [String: Any]
}

func probe_Foundation_NSCoding_u2_value_top_keys(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    var i: Int32 = 42
    var d: Double = 2.5
    archiver.encodeValue(ofObjCType: "i", at: &i)
    archiver.encodeValue(ofObjCType: "d", at: &d)
    archiver.finishEncoding()
    let data = archiver.encodedData
    r.record("top_keys", topScope(data)?.keys.sorted())
}
