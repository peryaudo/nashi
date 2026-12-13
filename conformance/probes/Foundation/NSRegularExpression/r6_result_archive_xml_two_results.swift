// SPDX-License-Identifier: Apache-2.0
// R6: one archive of two results that have equal range components.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r6_result_archive_xml_two_results(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"a(x)?"#, options: []) else { r.record("created", false); return }
    let s = "aa"
    let root = re.matches(in: s, range: NSRange(location: 0, length: s.utf16.count))
    guard root.count == 2 else { r.record("found", root.count); return }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true) else { r.record("archived", false); return }
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let xml = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) else { r.record("read", false); return }
    r.record("xml", String(data: xml, encoding: .utf8) ?? "nil")
}
