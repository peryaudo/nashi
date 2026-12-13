// SPDX-License-Identifier: Apache-2.0
// U33: with empty data.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_unarchive_unknown_name_without_data(_ r: Recorder) {
    let data = try! NSKeyedArchiver.archivedData(
        withRootObject: NSTimeZone(name: "Asia/Tokyo")!, requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    var xml = String(
        data: try! PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0),
        encoding: .utf8)!
    r.record("nameFound", xml.contains("<string>Asia/Tokyo</string>"))
    xml = xml.replacingOccurrences(of: "<string>Asia/Tokyo</string>", with: "<string>Nowhere/City</string>")
    var parts = xml.components(separatedBy: "<data>")
    for index in parts.indices.dropFirst() {
        let pieces = parts[index].components(separatedBy: "</data>")
        parts[index] = "</data>" + pieces.dropFirst().joined(separator: "</data>")
    }
    xml = parts.joined(separator: "<data>")
    do {
        let zone = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSTimeZone.self, from: Data(xml.utf8))
        r.record("name", zone?.name)
    } catch {
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
