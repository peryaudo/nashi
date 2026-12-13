// SPDX-License-Identifier: Apache-2.0
// A change of one object does not reach the subscriber of another object of the same class.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_observable_object_instances_independent(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var value = 0
    }
    let first = Model()
    let second = Model()
    var firstCount = 0
    var secondCount = 0
    let firstCancellable = first.objectWillChange.sink { _ in firstCount += 1 }
    let secondCancellable = second.objectWillChange.sink { _ in secondCount += 1 }
    first.value = 1
    first.value = 2
    r.record("first", firstCount)
    r.record("second", secondCount)
    withExtendedLifetime((firstCancellable, secondCancellable)) {}
}
