// SPDX-License-Identifier: Apache-2.0
// U7: whether a property can be marked @Foundation.Published.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_qualified_attribute(_ r: Recorder) {
    final class Model {
        @Foundation.Published var number = 0
    }
    let type: Any.Type = Model.self
    _ = type
    r.record("compiled", true)
}
