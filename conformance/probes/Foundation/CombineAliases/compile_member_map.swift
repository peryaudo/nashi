// SPDX-License-Identifier: Apache-2.0
// U5: whether map can be called on a published property's publisher with only Foundation imported.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_member_map(_ r: Recorder) {
    final class Model {
        @Published var number = 0
    }
    let model = Model()
    _ = model.$number.map { $0 + 1 }
    r.record("compiled", true)
}
