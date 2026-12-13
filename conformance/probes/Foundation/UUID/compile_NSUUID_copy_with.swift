// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.copy(with:).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_copy_with(_ r: Recorder) {
    let c: Any = NSUUID().copy(with: nil)
    _ = c
    r.record("compiles", true)
}
