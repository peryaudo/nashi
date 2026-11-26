// SPDX-License-Identifier: Apache-2.0
// Compile probe: a class and a structure conform to Cancellable with cancel() alone.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_protocol_Cancellable(_ r: Recorder) {
    final class Task: Cancellable {
        func cancel() {}
    }
    struct Stopper: Cancellable {
        func cancel() {}
    }
    func need<T: Cancellable>(_: T.Type) {}
    need(Task.self)
    need(Stopper.self)
    r.record("compiles", true)
}
