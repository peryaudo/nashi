// SPDX-License-Identifier: Apache-2.0
// Compile probe: init() takes nothing.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_CombineIdentifier_init(_ r: Recorder) {
    let make: () -> CombineIdentifier = CombineIdentifier.init
    _ = make
    r.record("compiles", true)
}
