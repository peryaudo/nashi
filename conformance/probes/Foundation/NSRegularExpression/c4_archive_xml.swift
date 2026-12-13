// SPDX-License-Identifier: Apache-2.0
// C4: the fields of an archived expression and their types.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c4_archive_xml(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"a|b"#, options: .caseInsensitive) else { r.record("created", false); return }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: re, requiringSecureCoding: true) else { r.record("archived", false); return }
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let xml = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) else { r.record("read", false); return }
    r.record("xml", String(data: xml, encoding: .utf8) ?? "nil")
}
