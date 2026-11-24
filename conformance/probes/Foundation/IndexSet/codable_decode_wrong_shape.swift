// SPDX-License-Identifier: Apache-2.0
// Decoding from JSON of another shape fails with an error.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_codable_decode_wrong_shape(_ r: Recorder) {
    let data = Data("[1, 2, 3]".utf8)
    var failed = false
    do { _ = try JSONDecoder().decode(IndexSet.self, from: data) } catch { failed = true }
    r.record("failed", failed)
}
