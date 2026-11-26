// SPDX-License-Identifier: Apache-2.0
// Compile probe: ObjectWillChangePublisher is a Publisher that cannot fail, defaults to ObservableObjectPublisher, and can be another type.
import Combine
import ProbeKit

func probe_Combine_Published_compile_ObservableObject_ObjectWillChangePublisher(_ r: Recorder) {
    final class Plain: ObservableObject {}
    final class Custom: ObservableObject {
        let objectWillChange = PassthroughSubject<Int, Never>()
    }
    func neverFails<P: Publisher>(_: P.Type) where P.Failure == Never {}
    func check<O: ObservableObject>(_: O.Type) {
        neverFails(O.ObjectWillChangePublisher.self)
    }
    let standard: ObservableObjectPublisher.Type = Plain.ObjectWillChangePublisher.self
    let custom: PassthroughSubject<Int, Never>.Type = Custom.ObjectWillChangePublisher.self
    _ = (standard, custom)

    r.record("compiles", true)
}
