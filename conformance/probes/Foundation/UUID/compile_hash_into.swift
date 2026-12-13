// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.hash(into:).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_hash_into(_ r: Recorder) {
    var h = Hasher()
    UUID().hash(into: &h)
    _ = h.finalize()
    r.record("compiles", true)
}
