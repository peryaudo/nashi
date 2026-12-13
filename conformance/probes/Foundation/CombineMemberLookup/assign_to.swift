// SPDX-License-Identifier: Apache-2.0
// CombineAliases U5: whether assign(to:) resolves on a published property's publisher when no probe file of the
// module imports Combine. This area holds Foundation-only files for that reason; add no other import to any of them.
import Foundation
import ProbeKit

func probe_Foundation_CombineMemberLookup_assign_to(_ r: Recorder) {
    final class Model {
        @Published var number = 4
        @Published var mirror = 0
    }
    let model = Model()
    model.$number.assign(to: &model.$mirror)
    let first = model.mirror
    model.number = 9
    r.record("mirror", [first, model.mirror])
}
