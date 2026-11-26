// SPDX-License-Identifier: Apache-2.0
// Compile probe: PassthroughSubject has an initializer without arguments.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_PassthroughSubject_init(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    let make: () -> PassthroughSubject<Int, Failed> = PassthroughSubject<Int, Failed>.init
    _ = make
    r.record("compiles", true)
}
