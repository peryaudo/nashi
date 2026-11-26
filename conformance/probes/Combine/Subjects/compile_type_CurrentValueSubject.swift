// SPDX-License-Identifier: Apache-2.0
// Compile probe: the class CurrentValueSubject, generic over its output and a failure that is an Error.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_type_CurrentValueSubject(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    func object<T: AnyObject>(_: T.Type) {}
    object(CurrentValueSubject<Int, Failed>.self)
    object(CurrentValueSubject<String, Never>.self)
    r.record("compiles", true)
}
