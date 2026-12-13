// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.customMirror.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_customMirror(_ r: Recorder) {
    let m: Mirror = UUID().customMirror
    _ = m
    r.record("compiles", true)
}
