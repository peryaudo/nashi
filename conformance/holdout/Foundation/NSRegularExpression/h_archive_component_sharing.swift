// SPDX-License-Identifier: Apache-2.0
// R8: shared or separate archive objects for range components that are not powers of two.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_archive_component_sharing(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"z"#, options: []) else { r.record("created", false); return }
    let values = [10, 3000, 100_000, 3 << 22, 1_000_000_007, 3 << 30, 5 << 30, 1_000_000_000_000,
                  3 << 45, 3 << 50, 3 << 51, 3 << 52, 3 << 53, 3 << 54, 5 << 55, 3 << 59]
    for value in values {
        var ranges = [NSRange](repeating: NSRange(location: value, length: value), count: 3)
        let result = ranges.withUnsafeMutableBufferPointer {
            NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: $0.count, regularExpression: re)
        }
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: result, requiringSecureCoding: true),
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let list = (plist as? [String: Any])?["$objects"] as? [Any] else { r.record("v\(value)", -1); continue }
        r.record("v\(value)", list.filter { ($0 as? NSNumber)?.int64Value == Int64(value) }.count)
    }
}
