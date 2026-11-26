// SPDX-License-Identifier: Apache-2.0
// Compile probe: a class that declares no objectWillChange gets one of type ObservableObjectPublisher.
import Combine
import ProbeKit

func probe_Combine_Published_compile_ObservableObject_objectWillChange_default(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number = 0
    }
    final class Plain: ObservableObject {}
    let get: (Model) -> ObservableObjectPublisher = { $0.objectWillChange }
    let plain: (Plain) -> ObservableObjectPublisher = { $0.objectWillChange }
    _ = (get, plain)

    r.record("compiles", true)
}
