// SPDX-License-Identifier: Apache-2.0
// Spec memo M1.
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_compile_combine_only_dispatch(_ r: Recorder) {
    func check() { _ = Just(1).receive(on: DispatchQueue.main) }
    _ = check
    r.record("compiles", true)
}
