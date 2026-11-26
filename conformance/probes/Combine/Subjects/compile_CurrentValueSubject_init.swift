// SPDX-License-Identifier: Apache-2.0
// Compile probe: CurrentValueSubject has an initializer that takes the first value without a label.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_CurrentValueSubject_init(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    let make: (Int) -> CurrentValueSubject<Int, Failed> = CurrentValueSubject<Int, Failed>.init(_:)
    _ = make
    r.record("compiles", true)
}
