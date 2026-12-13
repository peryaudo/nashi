// SPDX-License-Identifier: Apache-2.0
// U39: a known name in an archive that has no NS.data key.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_unarchive_without_data_key(_ r: Recorder) {
    let data = try! NSKeyedArchiver.archivedData(
        withRootObject: NSTimeZone(name: "America/St_Johns")!, requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    var xml = String(
        data: try! PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0),
        encoding: .utf8)!
    guard let key = xml.range(of: "<key>NS.data</key>") else {
        r.record("keyFound", false)
        return
    }
    r.record("keyFound", true)
    let value = xml[key.upperBound...].drop(while: { $0.isWhitespace })
    let closing = value.hasPrefix("<dict>") ? "</dict>" : value.hasPrefix("<data>") ? "</data>" : "<data/>"
    guard let end = xml.range(of: closing, range: key.upperBound..<xml.endIndex) else {
        r.record("valueFound", false)
        return
    }
    xml.removeSubrange(key.lowerBound..<end.upperBound)
    r.record("keyLeft", xml.contains("<key>NS.data</key>"))
    do {
        let zone = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSTimeZone.self, from: Data(xml.utf8))
        r.record("name", zone?.name)
        r.record("offset", zone?.secondsFromGMT(for: Date(timeIntervalSinceReferenceDate: 758635200)))
    } catch {
        r.record("errorDomain", (error as NSError).domain)
        r.record("errorCode", (error as NSError).code)
    }
}
