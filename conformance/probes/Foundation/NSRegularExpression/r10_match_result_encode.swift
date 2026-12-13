// SPDX-License-Identifier: Apache-2.0
// R10: encode(with:) of a matched result, called directly on a keyed archiver.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r10_match_result_encode(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: "a(b)") else { r.record("created", false); return }
    guard let result = re.firstMatch(in: "xab", range: NSRange(location: 0, length: 3)) else { r.record("found", false); return }
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    result.encode(with: archiver)
    archiver.finishEncoding()
    guard let plist = try? PropertyListSerialization.propertyList(from: archiver.encodedData, options: [], format: nil),
          let xml = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) else { r.record("read", false); return }
    r.record("xml", String(data: xml, encoding: .utf8) ?? "nil")
}
