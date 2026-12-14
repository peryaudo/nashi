// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_block(_ r: Recorder) {
    var received: [Int?] = []
    let predicate = NSPredicate { _, bindings in
        received.append(bindings?["v"] as? Int)
        return bindings != nil
    }
    r.record("ordinary", predicate.evaluate(with: nil))
    r.record("substituted", predicate.evaluate(with: nil, substitutionVariables: ["v": 4]))
    r.record("received", received.map { $0 ?? -1 })
}
