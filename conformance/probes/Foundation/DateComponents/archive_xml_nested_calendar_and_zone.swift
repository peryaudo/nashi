// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_xml_nested_calendar_and_zone(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let n = NSDateComponents()
    n.calendar = cal
    n.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    n.year = 2024
    let data = try! NSKeyedArchiver.archivedData(withRootObject: n, requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    let xml = try! PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
    r.record("xml", String(data: xml, encoding: .utf8)!)
}
