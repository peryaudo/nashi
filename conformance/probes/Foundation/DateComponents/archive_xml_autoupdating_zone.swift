// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_xml_autoupdating_zone(_ r: Recorder) {
    let saved = NSTimeZone.default
    defer { NSTimeZone.default = saved }
    NSTimeZone.default = TimeZone(identifier: "GMT")!
    let n = NSDateComponents()
    n.timeZone = TimeZone.autoupdatingCurrent
    let data = try! NSKeyedArchiver.archivedData(withRootObject: n, requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    let xml = try! PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
    r.record("xml", String(data: xml, encoding: .utf8)!)
}
