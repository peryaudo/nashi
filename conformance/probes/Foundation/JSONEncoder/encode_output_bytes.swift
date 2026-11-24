// SPDX-License-Identifier: Apache-2.0
// The result is UTF-8 without a byte-order mark or a final newline.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_encode_output_bytes(_ r: Recorder) {
    let e = JSONEncoder()
    let d = try? e.encode(["é"])
    r.record("bytes", d.map { $0.map { Int($0) } })
}
