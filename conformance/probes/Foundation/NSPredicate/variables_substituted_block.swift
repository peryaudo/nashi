// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_substituted_block(_ r: Recorder) {
    var seen: [Int] = []
    let template = NSPredicate { _, bindings in
        seen.append(bindings?["limit"] as? Int ?? -1)
        return true
    }
    let bound = template.withSubstitutionVariables(["limit": 7])
    _ = bound.evaluate(with: nil)
    _ = bound.evaluate(with: nil, substitutionVariables: ["limit": 11])
    _ = template.evaluate(with: nil)
    r.record("received", seen)
}
