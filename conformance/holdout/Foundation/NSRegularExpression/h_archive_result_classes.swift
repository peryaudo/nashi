// SPDX-License-Identifier: Apache-2.0
// R9: the class names an archive holds for results with other numbers of ranges.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_archive_result_classes(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"k"#, options: []) else { r.record("created", false); return }
    func names(_ result: NSTextCheckingResult) -> [String] {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: result, requiringSecureCoding: true),
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let list = (plist as? [String: Any])?["$objects"] as? [Any] else { return ["unread"] }
        return list.compactMap { ($0 as? [String: Any])?["$classname"] as? String }.filter { $0.hasSuffix("CheckingResult") }
    }
    for count in [2, 10, 20, 48, 100, 200, 500] {
        var ranges = [NSRange](repeating: NSRange(location: 4, length: 2), count: count)
        let result = ranges.withUnsafeMutableBufferPointer {
            NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: $0.count, regularExpression: re)
        }
        r.record("made \(count)", names(result))
    }
    for groups in [2, 9, 24] {
        let input = String(repeating: "m", count: groups)
        guard let matcher = try? NSRegularExpression(pattern: String(repeating: "(m)", count: groups), options: []),
              let result = matcher.firstMatch(in: input, range: NSRange(location: 0, length: input.utf16.count)) else { r.record("match \(groups)", "failed"); continue }
        r.record("match \(groups)", names(result))
    }
}
