// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_secure_coding(_ r: Recorder) {
    let n = NSLocale(localeIdentifier: "fr_FR")
    r.record("supportsSecureCoding", NSLocale.supportsSecureCoding)
    r.record("copyIdentity", (n.copy() as AnyObject) === n)
    r.record("copyEqual", (n.copy() as? NSLocale)?.isEqual(n))
    let data = try? NSKeyedArchiver.archivedData(withRootObject: n, requiringSecureCoding: true)
    r.record("archived", data != nil)
    let decoded = data.flatMap { try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSLocale.self, from: $0) }
    r.record("decodedIdentifier", decoded?.localeIdentifier)
    r.record("decodedEqual", decoded?.isEqual(n))
    if let data, let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any] {
        r.record("topKeys", plist.keys.sorted())
        let objects = (plist["$objects"] as? [Any]) ?? []
        r.record("objects", objects.map { o -> Any in
            if let s = o as? String { return s }
            if let d = o as? [String: Any] { return d.keys.sorted() }
            return "other"
        })
    }
}
