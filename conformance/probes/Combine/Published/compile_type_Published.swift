// SPDX-License-Identifier: Apache-2.0
// Compile probe: Published is a generic structure that can be written as the attribute of a property of a class.
import Combine
import ProbeKit

func probe_Combine_Published_compile_type_Published(_ r: Recorder) {
    final class Model {
        @Published var number = 0
        @Published var label: String?
    }
    let type: Published<Int>.Type = Published<Int>.self
    let wrapped: (Model) -> Int = { $0.number }
    _ = (type, wrapped)

    r.record("compiles", true)
}
