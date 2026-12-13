// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_standalone_locale_root(_ r: Recorder) {
    let root = NSLocale(localeIdentifier: "ja_JP")
    let data = try! NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
    let secure = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSLocale.self, from: data)
    r.record("secure", secure.map { "\($0.localeIdentifier)" } ?? "nil")
    let u = try! NSKeyedUnarchiver(forReadingFrom: data)
    u.requiresSecureCoding = false
    let loose = u.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSLocale
    r.record("nonsecure", loose.map { "\($0.localeIdentifier)" } ?? "nil")
}
