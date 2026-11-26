// SPDX-License-Identifier: Apache-2.0
// Compile probe: value of CurrentValueSubject is a property of the output type that can be read and set.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_CurrentValueSubject_value(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    typealias Tested = CurrentValueSubject<Int, Failed>
    let get: (Tested) -> Int = { $0.value }
    let set: (Tested, Int) -> Void = { $0.value = $1 }
    let path: ReferenceWritableKeyPath<Tested, Int> = \Tested.value
    _ = (get, set, path)
    r.record("compiles", true)
}
