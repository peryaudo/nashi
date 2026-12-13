// SPDX-License-Identifier: Apache-2.0
// U33: the zone file bytes of another zone are left in place.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_unarchive_unknown_name(_ r: Recorder) {
    let data = try! NSKeyedArchiver.archivedData(
        withRootObject: NSTimeZone(name: "Asia/Tokyo")!, requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    var xml = String(
        data: try! PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0),
        encoding: .utf8)!
    r.record("nameFound", xml.contains("<string>Asia/Tokyo</string>"))
    xml = xml.replacingOccurrences(of: "<string>Asia/Tokyo</string>", with: "<string>Nowhere/City</string>")
    do {
        let zone = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSTimeZone.self, from: Data(xml.utf8))
        r.record("name", zone?.name)
    } catch {
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
