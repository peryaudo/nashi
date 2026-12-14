// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_archive_secondary_builtin_only(_ r: Recorder) {
    func archive(_ value: CharacterSet) throws -> [String: Any]? {
        let data = try NSKeyedArchiver.archivedData(withRootObject: value as NSCharacterSet,
                                                    requiringSecureCoding: true)
        return try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
            as? [String: Any]
    }

    func archiveObjects(_ archive: [String: Any]?) -> [Any]? {
        archive?["$objects"] as? [Any]
    }

    func rootIndex(in objects: [Any]) -> Int? {
        objects.firstIndex { ($0 as? [String: Any])?["$class"] != nil }
    }

    func recordError(_ error: Error?) {
        let cocoaError = error.map { $0 as NSError }
        r.record("errorDomain", cocoaError?.domain)
        r.record("errorCode", cocoaError?.code)
    }

    do {
        guard var plist = try archive(.letters),
              var objects = archiveObjects(plist),
              let index = rootIndex(in: objects),
              var payload = objects[index] as? [String: Any],
              let primary = payload["NSBuiltinID"] as? NSNumber,
              payload["NSBitmap"] == nil, payload["NSBitmapObject"] == nil,
              let digits = archiveObjects(try archive(.decimalDigits)),
              let digitIndex = rootIndex(in: digits),
              let digitPayload = digits[digitIndex] as? [String: Any],
              let secondary = digitPayload["NSBuiltinID"] as? NSNumber,
              primary.int64Value != secondary.int64Value else {
            r.record("fixtureAvailable", false)
            return
        }

        payload["NSBuiltinID2"] = secondary
        payload.removeValue(forKey: "NSBuiltinID")
        objects[index] = payload
        plist["$objects"] = objects
        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
        let decoder = try NSKeyedUnarchiver(forReadingFrom: data)
        decoder.requiresSecureCoding = true
        decoder.decodingFailurePolicy = .setErrorAndReturn
        let decoded = decoder.decodeObject(of: NSCharacterSet.self, forKey: NSKeyedArchiveRootObjectKey)
        decoder.finishDecoding()
        let points: [UInt32] = [33, 48, 65, 97, 0x0661, 0x10400]
        r.record("decoded", decoded != nil)
        r.record("members", decoded.map { set in points.filter { set.longCharacterIsMember($0) } })
        recordError(decoder.error)
    } catch {
        r.record("decoded", false)
        recordError(error)
    }
}
