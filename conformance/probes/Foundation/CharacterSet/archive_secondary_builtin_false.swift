// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_archive_secondary_builtin_false(_ r: Recorder) {
    var bitmap = Data(repeating: 0, count: 16385)
    bitmap[12] = 2
    bitmap[8192] = 1
    bitmap[8193 + 0xF600 / 8] = 1
    let bitmapSet = NSCharacterSet(bitmapRepresentation: bitmap)
    func archive(_ set: NSCharacterSet) throws -> [String: Any]? {
        let data = try NSKeyedArchiver.archivedData(withRootObject: set, requiringSecureCoding: true)
        return try PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
    }
    func fields(_ archive: [String: Any]?) -> [String: Any]? {
        (archive?["$objects"] as? [Any])?.compactMap { $0 as? [String: Any] }
            .first { $0["$class"] != nil }
    }
    do {
        let builtin = fields(try archive(CharacterSet.letters as NSCharacterSet))?["NSBuiltinID"] as? NSNumber
        guard let builtin, var plist = try archive(bitmapSet),
              var objects = plist["$objects"] as? [Any],
              let index = objects.firstIndex(where: { ($0 as? [String: Any])?["$class"] != nil }),
              var payload = objects[index] as? [String: Any],
              payload["NSBitmap"] != nil || payload["NSBitmapObject"] != nil else {
            r.record("bitmapFixtureAvailable", false)
            return
        }
        payload["NSBuiltinID2"] = builtin
        let inverted: Bool? = false
        payload["NSIsInverted2"] = inverted
        objects[index] = payload
        plist["$objects"] = objects
        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        unarchiver.requiresSecureCoding = true
        unarchiver.decodingFailurePolicy = .setErrorAndReturn
        let decoded = unarchiver.decodeObject(of: NSCharacterSet.self, forKey: NSKeyedArchiveRootObjectKey)
        unarchiver.finishDecoding()
        let points: [UInt32] = [33, 97, 98, 0x1F600, 0x1F601]
        r.record("decoded", decoded != nil)
        r.record("members", decoded.map { set in points.filter { set.longCharacterIsMember($0) } })
    } catch {
        r.record("archiveSucceeded", false)
    }
}
