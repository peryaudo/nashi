// SPDX-License-Identifier: Apache-2.0
// U6: whether the unqualified names are unambiguous with both Foundation and Combine imported.
import Foundation
import Combine
import ProbeKit

func probe_Foundation_CombineAliases_compile_unqualified_names_both_imports(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number = 0
    }
    let type: Any.Type = Published<Int>.self
    let object: any ObservableObject = Model()
    _ = (type, object)
    r.record("compiled", true)
}
