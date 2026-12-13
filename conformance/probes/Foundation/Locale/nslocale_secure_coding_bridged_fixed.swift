// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_secure_coding_bridged_fixed(_ r: Recorder) {
    let original: Locale = Locale(identifier: "en_GB@calendar=japanese")
    let n = original as NSLocale
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: n, requiringSecureCoding: true) else {
        r.record("archived", false)
        return
    }
    r.record("archived", true)
    // A value other than a string or a list of strings is recorded as its XML property list form.
    func text(_ v: Any) -> Any {
        if let s = v as? String { return s }
        if let a = v as? [String] { return a }
        guard let xml = try? PropertyListSerialization.data(fromPropertyList: [v], format: .xml, options: 0),
              let s = String(data: xml, encoding: .utf8),
              let start = s.range(of: "<array>"),
              let end = s.range(of: "</array>", options: .backwards) else { return "other" }
        return s[start.upperBound..<end.lowerBound].split(whereSeparator: { $0.isWhitespace }).joined()
    }
    let plist = (try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)) as? [String: Any]
    let objects = (plist?["$objects"] as? [Any]) ?? []
    r.record("objects", objects.map { o -> Any in
        if let d = o as? [String: Any] { return d.mapValues(text) }
        return text(o)
    })
    guard let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSLocale.self, from: data) else {
        r.record("decoded", false)
        return
    }
    let back = decoded as Locale
    r.record("decodedIdentifier", decoded.localeIdentifier)
    r.record("decodedIsEqual", decoded.isEqual(n))
    r.record("equalsOriginal", back == original)
    r.record("equalsFixed", back == Locale(identifier: decoded.localeIdentifier))
    r.record("equalsCurrent", back == Locale.current)
    r.record("equalsAutoupdating", back == Locale.autoupdatingCurrent)
}
