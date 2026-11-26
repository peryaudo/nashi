// SPDX-License-Identifier: Apache-2.0
// Compile probe: ObservableObject is a protocol that only classes adopt, and a class adopts it without declaring anything.
import Combine
import ProbeKit

func probe_Combine_Published_compile_protocol_ObservableObject(_ r: Recorder) {
    final class Model: ObservableObject {}
    func object<O: ObservableObject>(_ value: O) -> AnyObject {
        value
    }
    let existential: (Model) -> any ObservableObject = { $0 }
    _ = existential

    r.record("compiles", true)
}
