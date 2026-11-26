// SPDX-License-Identifier: Apache-2.0
// Compile probe: a property of a class marked @Published can be read, set, modified in place, and named by a reference-writable key path.
import Combine
import ProbeKit

func probe_Combine_Published_compile_Published_wrapped_property(_ r: Recorder) {
    final class Model {
        @Published var number = 0
        @Published var items: [Int] = []
    }
    let get: (Model) -> Int = { $0.number }
    let set: (Model, Int) -> Void = { $0.number = $1 }
    let modify: (Model) -> Void = { $0.items.append(1) }
    let path: ReferenceWritableKeyPath<Model, Int> = \Model.number
    _ = (get, set, modify, path)

    r.record("compiles", true)
}
