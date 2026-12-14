// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.comparisonPredicateModifier.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_comparisonPredicateModifier(_ r: Recorder) {
    let _: (NSComparisonPredicate) -> NSComparisonPredicate.Modifier = { $0.comparisonPredicateModifier }
    r.record("compiles", true)
}
