// SPDX-License-Identifier: Apache-2.0
// R6: the archive of a result whose equal range components are large.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r6_result_archive_xml_large_equal(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"(a)(b)"#, options: []) else { r.record("created", false); return }
    var ranges = [
        NSRange(location: 1 << 56, length: 1 << 56),
        NSRange(location: 1 << 56, length: 1 << 56),
        NSRange(location: 1 << 56, length: 1 << 56),
    ]
    let root = ranges.withUnsafeMutableBufferPointer {
        NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: $0.count, regularExpression: re)
    }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true) else { r.record("archived", false); return }
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let xml = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) else { r.record("read", false); return }
    r.record("xml", String(data: xml, encoding: .utf8) ?? "nil")
}
