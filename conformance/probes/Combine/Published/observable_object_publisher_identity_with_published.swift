// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether two reads of the synthesized objectWillChange of an object with a published property give the same publisher object.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_publisher_identity_with_published(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    let first = model.objectWillChange
    let second = model.objectWillChange
    r.record("same object", first === second)
}
