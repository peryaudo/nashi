// SPDX-License-Identifier: Apache-2.0
// Compile probe: whether ImmediateScheduler is Sendable on the Mac (a build error of Xcode says it is not) (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_compile_sendable_ImmediateScheduler(_ r: Recorder) {
    func need<T: Sendable>(_: T) {}
    need(ImmediateScheduler.shared)
    r.record("compiles", true)
}
