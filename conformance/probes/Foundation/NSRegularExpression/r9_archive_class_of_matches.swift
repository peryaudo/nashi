// SPDX-License-Identifier: Apache-2.0
// R9: the class an archive names for a matched result with many capture groups.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r9_archive_class_of_matches(_ r: Recorder) {
    for groups in [0, 3, 4, 5, 6, 7, 8, 12, 16, 32, 64] {
        let pattern = groups == 0 ? "a" : String(repeating: "(a)", count: groups)
        let input = String(repeating: "a", count: max(groups, 1))
        guard let re = try? NSRegularExpression(pattern: pattern, options: []),
              let result = re.firstMatch(in: input, range: NSRange(location: 0, length: input.utf16.count)),
              let data = try? NSKeyedArchiver.archivedData(withRootObject: result, requiringSecureCoding: true),
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let list = (plist as? [String: Any])?["$objects"] as? [Any] else { r.record("g\(groups)", "failed"); continue }
        let names = list.compactMap { ($0 as? [String: Any])?["$classname"] as? String }.filter { $0.hasSuffix("CheckingResult") }
        r.record("g\(groups)", ["\(result.numberOfRanges)"] + names)
    }
}
