// SPDX-License-Identifier: Apache-2.0
// U3: whether ObservableObjectPublisher can be compared with a model's publisher type with only Foundation imported.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_objectWillChange_publisher_comparison(_ r: Recorder) {
    final class Model: ObservableObject {}
    let equal = Model.ObjectWillChangePublisher.self == ObservableObjectPublisher.self
    _ = equal
    r.record("compiled", true)
}
