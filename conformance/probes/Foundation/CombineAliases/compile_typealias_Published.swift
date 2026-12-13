// SPDX-License-Identifier: Apache-2.0
// Compile probe: with only Foundation imported, Published is a type and an attribute of a property.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_typealias_Published(_ r: Recorder) {
    final class Model {
        @Published var number = 0
    }
    let type: Any.Type = Published<Int>.self
    let wrapped: (Model) -> Int = { $0.number }
    _ = (type, wrapped)
    r.record("compiled", true)
}
