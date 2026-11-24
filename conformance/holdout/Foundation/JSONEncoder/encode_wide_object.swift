// SPDX-License-Identifier: Apache-2.0
// A dictionary of three hundred keys, sorted.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_encode_wide_object(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting = .sortedKeys
    var d: [String: Int] = [:]
    for i in 0..<300 { d["k\(i)"] = i }
    let s = (try? e.encode(d)).flatMap { String(data: $0, encoding: .utf8) }
    r.record("count", s?.count)
    r.record("prefix", s.map { String($0.prefix(24)) })
}
