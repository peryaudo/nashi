// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_substituted_block_other(_ r: Recorder) {
    var seen: [String] = []
    let template = NSPredicate { _, bindings in
        seen.append(bindings?["label"] as? String ?? "absent")
        return true
    }
    let bound = template.withSubstitutionVariables(["label": "oak"])
    _ = bound.evaluate(with: "leaf")
    _ = bound.evaluate(with: "leaf", substitutionVariables: ["label": "pine"])
    _ = template.evaluate(with: "leaf")
    r.record("received", seen)
}
