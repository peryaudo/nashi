// SPDX-License-Identifier: Apache-2.0
// R6: the fields and types of an archived result with no capture group.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r6_result_archive_xml_present(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"c+"#, options: .caseInsensitive) else { r.record("created", false); return }
    let s = "abCCd"
    guard let x = re.firstMatch(in: s, range: NSRange(location: 0, length: s.utf16.count)) else { r.record("found", false); return }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: x, requiringSecureCoding: true) else { r.record("archived", false); return }
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let xml = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) else { r.record("read", false); return }
    r.record("xml", String(data: xml, encoding: .utf8) ?? "nil")
}
