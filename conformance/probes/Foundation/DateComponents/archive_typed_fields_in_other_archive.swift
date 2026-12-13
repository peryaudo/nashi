// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_typed_fields_in_other_archive(_ r: Recorder) {
    let a = NSKeyedArchiver(requiringSecureCoding: true)
    a.encode(NSCalendar(identifier: .buddhist)!, forKey: "c")
    a.encode(NSLocale(localeIdentifier: "fr_FR"), forKey: "l")
    a.encode(NSTimeZone(name: "Europe/Paris")!, forKey: "z")
    a.finishEncoding()
    let data = a.encodedData
    let s = try! NSKeyedUnarchiver(forReadingFrom: data)
    s.requiresSecureCoding = true
    let sc = s.decodeObject(of: NSCalendar.self, forKey: "c")
    let sl = s.decodeObject(of: NSLocale.self, forKey: "l")
    let sz = s.decodeObject(of: NSTimeZone.self, forKey: "z")
    r.record("secureCalendar", sc.map { $0.calendarIdentifier.rawValue } ?? "nil")
    r.record("secureLocale", sl.map { $0.localeIdentifier } ?? "nil")
    r.record("secureZone", sz.map { $0.name } ?? "nil")
    let n = try! NSKeyedUnarchiver(forReadingFrom: data)
    n.requiresSecureCoding = false
    r.record("looseCalendar", (n.decodeObject(forKey: "c") as? NSCalendar).map { $0.calendarIdentifier.rawValue } ?? "nil")
    r.record("looseLocale", (n.decodeObject(forKey: "l") as? NSLocale).map { $0.localeIdentifier } ?? "nil")
    r.record("looseZone", (n.decodeObject(forKey: "z") as? NSTimeZone).map { $0.name } ?? "nil")
}
