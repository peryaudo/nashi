// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_independent_thresholds(_ r: Recorder) {
    let template = NSPredicate(format: "score >= $minimum")
    let broad = template.withSubstitutionVariables(["minimum": 3])
    let narrow = template.withSubstitutionVariables(["minimum": 6])
    let objects = [["score": 1], ["score": 3], ["score": 6]]
    r.record("broad", objects.map { broad.evaluate(with: $0) })
    r.record("narrow", objects.map { narrow.evaluate(with: $0) })
    r.record("template", objects.map {
        template.evaluate(with: $0, substitutionVariables: ["minimum": 1])
    })
}
