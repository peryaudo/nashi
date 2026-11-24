// SPDX-License-Identifier: Apache-2.0
// The bytes of a small object.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_encode_output_bytes_object(_ r: Recorder) {
    let e = JSONEncoder()
    let d = try? e.encode(["k": "ü"])
    r.record("bytes", d.map { $0.map { Int($0) } })
}
