// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(wrappedValue:) of Published takes the value and is what a default value of the property uses.
import Combine
import ProbeKit

func probe_Combine_Published_compile_Published_init_wrappedValue(_ r: Recorder) {
    final class Model {
        @Published var number: Int = 7
    }
    let make: (Int) -> Published<Int> = Published<Int>.init(wrappedValue:)
    _ = (make, Model.self)

    r.record("compiles", true)
}
