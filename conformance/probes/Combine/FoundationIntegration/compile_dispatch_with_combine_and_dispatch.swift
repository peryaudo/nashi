// SPDX-License-Identifier: Apache-2.0
// Spec memo M1.
import Combine
import Dispatch
import ProbeKit

func probe_Combine_FoundationIntegration_compile_dispatch_with_combine_and_dispatch(_ r: Recorder) {
    func check() { _ = Just(1).receive(on: DispatchQueue.main) }
    _ = check
    r.record("compiles", true)
}
