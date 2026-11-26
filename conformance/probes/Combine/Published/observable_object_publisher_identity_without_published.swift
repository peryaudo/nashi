// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether two reads of the synthesized objectWillChange of an object without published properties give the same publisher object.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_publisher_identity_without_published(_ r: Recorder) {
    final class Model: ObservableObject {
        var plain: Int
        init(_ plain: Int) {
            self.plain = plain
        }
    }
    let model = Model(1)
    let first = model.objectWillChange
    let second = model.objectWillChange
    r.record("same object", first === second)
}
