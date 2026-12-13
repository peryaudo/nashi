// SPDX-License-Identifier: Apache-2.0
// R8: the archive of a made result whose repeated range locations are below zero.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r8_archive_negative_components(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"(a)(b)(c)"#, options: []) else { r.record("created", false); return }
    var ranges = [
        NSRange(location: -1, length: 0),
        NSRange(location: -1, length: 0),
        NSRange(location: -(1 << 31) - 1, length: 0),
        NSRange(location: -(1 << 31) - 1, length: 0),
    ]
    let root = ranges.withUnsafeMutableBufferPointer {
        NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: $0.count, regularExpression: re)
    }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true) else { r.record("archived", false); return }
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let xml = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) else { r.record("read", false); return }
    r.record("xml", String(data: xml, encoding: .utf8) ?? "nil")
}
