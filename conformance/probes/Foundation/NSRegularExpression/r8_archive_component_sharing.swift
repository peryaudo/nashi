// SPDX-License-Identifier: Apache-2.0
// R8: up to which size equal range components of an archive are one object.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r8_archive_component_sharing(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"(a)"#, options: []) else { r.record("created", false); return }
    // The number of archive objects that hold `value` when two ranges carry it four times.
    func objects(_ value: Int) -> Int {
        var ranges = [NSRange(location: value, length: value), NSRange(location: value, length: value)]
        let result = ranges.withUnsafeMutableBufferPointer {
            NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: $0.count, regularExpression: re)
        }
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: result, requiringSecureCoding: true),
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let list = (plist as? [String: Any])?["$objects"] as? [Any] else { return -1 }
        return list.filter { ($0 as? NSNumber)?.int64Value == Int64(value) }.count
    }
    // For each power of two: the counts of one below it, of it and of one above it.
    for k in 0...61 {
        r.record("p\(k)", [objects((1 << k) - 1), objects(1 << k), objects((1 << k) + 1)])
    }
}
