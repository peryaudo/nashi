// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_archive_payload_bitmap(_ r: Recorder) {
    var bitmap = Data(repeating: 0, count: 16385)
    bitmap[12] = 2
    bitmap[8192] = 1
    bitmap[8193 + 0xF600 / 8] = 1
    let bitmapSet = NSCharacterSet(bitmapRepresentation: bitmap)
    let set = bitmapSet
    func archive(_ set: NSCharacterSet) throws -> [String: Any]? {
        let data = try NSKeyedArchiver.archivedData(withRootObject: set, requiringSecureCoding: true)
        return try PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
    }
    func fields(_ archive: [String: Any]?) -> [String: Any]? {
        (archive?["$objects"] as? [Any])?.compactMap { $0 as? [String: Any] }
            .first { $0["$class"] != nil }
    }
    do {
        let payload = fields(try archive(set)) ?? [:]
        r.record("keys", payload.keys.sorted())
        for key in ["NSBuiltinID", "NSRange", "NSBuiltinID2"] {
            r.record(key, (payload[key] as? NSNumber)?.int64Value)
        }
        for key in ["NSIsInverted", "NSIsInverted2"] {
            r.record(key, (payload[key] as? NSNumber)?.boolValue)
        }
        let data = try NSKeyedArchiver.archivedData(withRootObject: set, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSCharacterSet.self, from: data)
        let points: [UInt32] = [33, 97, 98, 0x1F600]
        r.record("members", decoded.map { set in points.filter { set.longCharacterIsMember($0) } })
    } catch {
        r.record("archiveSucceeded", false)
    }
}
