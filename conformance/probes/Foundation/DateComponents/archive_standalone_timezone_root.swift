// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_standalone_timezone_root(_ r: Recorder) {
    let root = NSTimeZone(name: "Asia/Tokyo")!
    let data = try! NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
    let secure = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSTimeZone.self, from: data)
    r.record("secure", secure.map { "\($0.name) \($0.secondsFromGMT(for: Date(timeIntervalSince1970: 0)))" } ?? "nil")
    let u = try! NSKeyedUnarchiver(forReadingFrom: data)
    u.requiresSecureCoding = false
    let loose = u.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSTimeZone
    r.record("nonsecure", loose.map { "\($0.name) \($0.secondsFromGMT(for: Date(timeIntervalSince1970: 0)))" } ?? "nil")
}
