// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) takes any object.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_CombineIdentifier_init_object(_ r: Recorder) {
    let make: (AnyObject) -> CombineIdentifier = CombineIdentifier.init(_:)
    _ = make
    r.record("compiles", true)
}
