// SPDX-License-Identifier: Apache-2.0
// An array of a thousand integers.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_encode_large_array(_ r: Recorder) {
    let e = JSONEncoder()
    let s = (try? e.encode(Array(0..<1000))).flatMap { String(data: $0, encoding: .utf8) }
    r.record("count", s?.count)
    r.record("prefix", s.map { String($0.prefix(12)) })
    r.record("suffix", s.map { String($0.suffix(9)) })
}
