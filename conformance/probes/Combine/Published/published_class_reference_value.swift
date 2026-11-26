// SPDX-License-Identifier: Apache-2.0
// a change inside an object the property refers to publishes nothing; replacing the reference publishes.
import Combine
import ProbeKit

func probe_Combine_Published_published_class_reference_value(_ r: Recorder) {
    final class Item {
        var count: Int
        init(_ count: Int) {
            self.count = count
        }
    }
    final class Model {
        @Published var item: Item
        init(_ item: Item) {
            self.item = item
        }
    }
    let model = Model(Item(1))
    var counts: [Int] = []
    let cancellable = model.$item.sink { counts.append($0.count) }
    model.item.count = 2
    r.record("after a member change", counts)
    model.item = Item(3)
    r.record("after a replacement", counts)
    withExtendedLifetime(cancellable) {}
}
