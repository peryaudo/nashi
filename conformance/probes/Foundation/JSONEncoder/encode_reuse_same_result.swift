// SPDX-License-Identifier: Apache-2.0
// The encoder is reusable: the same value encodes to the same bytes twice.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_encode_reuse_same_result(_ r: Recorder) {
    let e = JSONEncoder()
    let first = try? e.encode(["a", "b"])
    let second = try? e.encode(["a", "b"])
    r.record("equal", first == second)
    r.record("json", first.flatMap { String(data: $0, encoding: .utf8) })
}
