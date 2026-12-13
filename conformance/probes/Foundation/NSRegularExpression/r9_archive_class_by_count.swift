// SPDX-License-Identifier: Apache-2.0
// R9: the class an archive names for a made result, by its number of ranges.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r9_archive_class_by_count(_ r: Recorder) {
    guard let re = try? NSRegularExpression(pattern: #"(a)"#, options: []) else { r.record("created", false); return }
    var names: [String] = []
    var chains: [String: [String]] = [:]
    for count in Array(1...40) + [63, 64, 65, 127, 128, 129, 255, 256, 257, 1000] {
        var ranges = [NSRange](repeating: NSRange(location: 1, length: 1), count: count)
        let result = ranges.withUnsafeMutableBufferPointer {
            NSTextCheckingResult.regularExpressionCheckingResult(ranges: $0.baseAddress!, count: $0.count, regularExpression: re)
        }
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: result, requiringSecureCoding: true),
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let list = (plist as? [String: Any])?["$objects"] as? [Any] else { names.append("\(count) unread"); continue }
        for case let entry as [String: Any] in list {
            guard let name = entry["$classname"] as? String, name.hasSuffix("CheckingResult") else { continue }
            names.append("\(count) \(name)")
            chains[name] = entry["$classes"] as? [String] ?? []
        }
    }
    r.record("classes", names)
    for name in chains.keys.sorted() { r.record("chain \(name)", chains[name] ?? []) }
}
