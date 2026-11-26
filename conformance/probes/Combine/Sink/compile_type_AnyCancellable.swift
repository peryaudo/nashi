// SPDX-License-Identifier: Apache-2.0
// Compile probe: the final class AnyCancellable.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_type_AnyCancellable(_ r: Recorder) {
    func need<T: AnyObject>(_: T.Type) {}
    need(AnyCancellable.self)
    r.record("compiles", true)
}
