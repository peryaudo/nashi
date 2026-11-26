// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what an append to an array held by the property publishes, and how often.
import Combine
import ProbeKit

func probe_Combine_Published_published_array_append_in_place(_ r: Recorder) {
    final class Model {
        @Published var items: [Int] = [1]
    }
    let model = Model()
    var seen: [[Int]] = []
    let cancellable = model.$items.sink { seen.append($0) }
    model.items.append(2)
    model.items.append(3)
    r.record("seen", seen)
    r.record("property", model.items)
    withExtendedLifetime(cancellable) {}
}
