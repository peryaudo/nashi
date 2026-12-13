// SPDX-License-Identifier: Apache-2.0
// U2: what a sink on objectWillChange reads while two published properties are set in turn.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_object_will_change_two_properties_other(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var left = 1
        @Published var right = 2
    }
    let model = Model()
    var read: [[Int]] = []
    let cancellable = model.objectWillChange.sink { _ in read.append([model.left, model.right]) }
    model.right = 7
    model.left = 5
    model.left = 5
    r.record("read", read)
    withExtendedLifetime(cancellable) {}
}
