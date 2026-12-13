// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_standalone_calendar_root(_ r: Recorder) {
    let root = NSCalendar(identifier: .gregorian)!
    let data = try! NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
    let secure = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSCalendar.self, from: data)
    r.record("secure", secure.map { "\($0.calendarIdentifier.rawValue)" } ?? "nil")
    let u = try! NSKeyedUnarchiver(forReadingFrom: data)
    u.requiresSecureCoding = false
    let loose = u.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSCalendar
    r.record("nonsecure", loose.map { "\($0.calendarIdentifier.rawValue)" } ?? "nil")
}
