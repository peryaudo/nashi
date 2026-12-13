// SPDX-License-Identifier: Apache-2.0
// U5: whether assign(to:) can be called on a published property's publisher with only Foundation imported.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_member_assign_to(_ r: Recorder) {
    final class Model {
        @Published var number = 0
        @Published var mirror = 0
    }
    let model = Model()
    model.$number.assign(to: &model.$mirror)
    r.record("compiled", true)
}
