// SPDX-License-Identifier: Apache-2.0
// CombineAliases U5: whether map resolves on a published property's publisher when no probe file of the module
// imports Combine, and which type it returns. This area holds Foundation-only files for that reason; add no other
// import to any of them.
import Foundation
import ProbeKit

func probe_Foundation_CombineMemberLookup_map(_ r: Recorder) {
    final class Model {
        @Published var number = 0
    }
    let model = Model()
    let mapped = model.$number.map { $0 + 1 }
    r.record("type", String(reflecting: type(of: mapped)))
}
