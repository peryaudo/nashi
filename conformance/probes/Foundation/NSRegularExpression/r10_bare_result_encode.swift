// SPDX-License-Identifier: Apache-2.0
// R10: encode(with:) of a result made with no argument, on a keyed archiver.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r10_bare_result_encode(_ r: Recorder) {
    let result = NSTextCheckingResult()
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    result.encode(with: archiver)
    archiver.finishEncoding()
    guard let plist = try? PropertyListSerialization.propertyList(from: archiver.encodedData, options: [], format: nil),
          let xml = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) else { r.record("read", false); return }
    r.record("xml", String(data: xml, encoding: .utf8) ?? "nil")
}
