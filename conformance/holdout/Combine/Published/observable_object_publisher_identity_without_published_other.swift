// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether two reads of the synthesized objectWillChange of an object without published properties give the same publisher object.
// The public set observes the same behavior with other inputs in observable_object_publisher_identity_without_published.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_publisher_identity_without_published_other(_ r: Recorder) {
    final class Model: ObservableObject {
        var plain: String
        init(_ plain: String) {
            self.plain = plain
        }
    }
    let model = Model("x")
    let first = model.objectWillChange
    let second = model.objectWillChange
    r.record("same object", first === second)
}
