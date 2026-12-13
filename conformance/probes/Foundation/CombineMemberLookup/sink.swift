// SPDX-License-Identifier: Apache-2.0
// CombineAliases U5: whether sink resolves on a published property's publisher when no probe file of the module
// imports Combine. This area holds Foundation-only files for that reason; add no other import to any of them.
import Foundation
import ProbeKit

func probe_Foundation_CombineMemberLookup_sink(_ r: Recorder) {
    final class Model {
        @Published var number = 3
    }
    let model = Model()
    var values: [Int] = []
    let subscription = model.$number.sink { values.append($0) }
    model.number = 8
    r.record("values", values)
    withExtendedLifetime(subscription) {}
}
