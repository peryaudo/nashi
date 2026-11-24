// SPDX-License-Identifier: Apache-2.0
// Compile probe: debugDescription is a read-only String.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_debugDescription(_ r: Recorder) {
    let k: KeyPath<Data, String> = \Data.debugDescription
    _ = k
    r.record("compiles", true)
}
