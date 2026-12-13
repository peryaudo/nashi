// SPDX-License-Identifier: Apache-2.0
// The archive of a result.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_archive_result_xml(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"(\d+)(px)?"#, options: []) else { r.record("created", false); return }
    let s = "w 640 h"
    guard let x = re.firstMatch(in: s, range: NSRange(location: 0, length: s.utf16.count)) else { r.record("found", false); return }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: x, requiringSecureCoding: true) else { r.record("archived", false); return }
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let xml = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) else { r.record("read", false); return }
    r.record("xml", String(data: xml, encoding: .utf8) ?? "nil")
}
