// SPDX-License-Identifier: Apache-2.0
// Compile probe: description is a String.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_CombineIdentifier_description(_ r: Recorder) {
    let read: (CombineIdentifier) -> String = { $0.description }
    _ = read
    r.record("compiles", true)
}
