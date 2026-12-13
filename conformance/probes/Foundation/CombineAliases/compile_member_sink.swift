// SPDX-License-Identifier: Apache-2.0
// U5: whether sink can be called on a published property's publisher with only Foundation imported.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_member_sink(_ r: Recorder) {
    final class Model {
        @Published var number = 0
    }
    let model = Model()
    _ = model.$number.sink { _ in }
    r.record("compiled", true)
}
