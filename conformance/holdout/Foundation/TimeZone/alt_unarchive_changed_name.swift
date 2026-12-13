// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_unarchive_changed_name(_ r: Recorder) {
    let data = try! NSKeyedArchiver.archivedData(
        withRootObject: NSTimeZone(forSecondsFromGMT: 3600), requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    let xml = String(
        data: try! PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0),
        encoding: .utf8)!
    r.record("supports", NSTimeZone.supportsSecureCoding)
    for (label, name) in [("unknown", "Europe/Atlantis"), ("offset", "GMT-0700")] {
        let changed = xml.replacingOccurrences(of: "<string>GMT+0100</string>", with: "<string>\(name)</string>")
        do {
            let zone = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSTimeZone.self, from: Data(changed.utf8))
            r.record("\(label).name", zone?.name)
        } catch {
            r.record("\(label).errorDomain", (error as NSError).domain)
            r.record("\(label).errorCode", (error as NSError).code)
        }
    }
}
