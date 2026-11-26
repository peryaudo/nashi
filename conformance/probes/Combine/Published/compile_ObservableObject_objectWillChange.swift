// SPDX-License-Identifier: Apache-2.0
// Compile probe: objectWillChange is a readable property of the associated publisher type.
import Combine
import ProbeKit

func probe_Combine_Published_compile_ObservableObject_objectWillChange(_ r: Recorder) {
    final class Custom: ObservableObject {
        let objectWillChange = PassthroughSubject<Int, Never>()
    }
    func get<O: ObservableObject>(_ object: O) -> O.ObjectWillChangePublisher {
        object.objectWillChange
    }
    let custom: (Custom) -> PassthroughSubject<Int, Never> = { $0.objectWillChange }
    _ = custom

    r.record("compiles", true)
}
