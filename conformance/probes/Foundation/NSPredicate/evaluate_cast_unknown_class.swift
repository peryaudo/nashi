// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_unknown_class(_ r: Recorder) {
    let expression = NSExpression(format: "CAST(value, 'NashiPredicateProbeUnknownCastTarget')")
    r.record("format", expression.description)
}
