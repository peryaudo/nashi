// SPDX-License-Identifier: Apache-2.0
// a write through a reference-writable key path to the property publishes like a plain set.
import Combine
import ProbeKit

func probe_Combine_Published_published_key_path_write(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var values: [Int] = []
    let cancellable = model.$number.sink { values.append($0) }
    let path: ReferenceWritableKeyPath<Model, Int> = \Model.number
    model[keyPath: path] = 2
    r.record("values", values)
    r.record("read through the key path", model[keyPath: path])
    withExtendedLifetime(cancellable) {}
}
