// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_substituted_block_keys(_ r: Recorder) {
    var calls = 0
    var bindingsWereNil: Bool?
    var receivedKeys: [String]?
    let template = NSPredicate { _, bindings in
        calls += 1
        bindingsWereNil = bindings == nil
        receivedKeys = bindings.map { $0.keys.sorted() }
        return true
    }
    let bound = template.withSubstitutionVariables(["limit": 7, "label": "leaf"])
    _ = bound.evaluate(with: nil)
    r.record("calls", calls)
    r.record("bindingsWereNil", bindingsWereNil)
    r.record("receivedKeys", receivedKeys)
}
