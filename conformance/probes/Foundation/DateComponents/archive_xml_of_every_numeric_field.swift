// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_xml_of_every_numeric_field(_ r: Recorder) {
    let n = NSDateComponents()
    n.era = 1; n.year = 2024; n.month = 3; n.day = 10; n.hour = 11; n.minute = 12; n.second = 13
    n.nanosecond = 14; n.weekday = 1; n.weekdayOrdinal = 2; n.quarter = 3; n.weekOfMonth = 4
    n.weekOfYear = 15; n.yearForWeekOfYear = 2023; n.dayOfYear = 70
    let data = try! NSKeyedArchiver.archivedData(withRootObject: n, requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    let xml = try! PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
    r.record("xml", String(data: xml, encoding: .utf8)!)
}
