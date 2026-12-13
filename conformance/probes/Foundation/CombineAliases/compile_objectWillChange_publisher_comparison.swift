// SPDX-License-Identifier: Apache-2.0
// U3: whether a model's synthesized publisher type is ObservableObjectPublisher. The name needs
// Combine imported (memo, "Names that need import Combine").
import Foundation
import Combine
import ProbeKit

func probe_Foundation_CombineAliases_compile_objectWillChange_publisher_comparison(_ r: Recorder) {
    final class Model: ObservableObject {}
    r.record("equal", Model.ObjectWillChangePublisher.self == ObservableObjectPublisher.self)
}
