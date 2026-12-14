// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_compound_variable_comparison(_ r: Recorder) {
    let _: (NSExpression, String, NSPredicate, [String: Any]) -> NSPredicate = {
        key, variable, other, bindings in
        let comparison = NSComparisonPredicate(
            leftExpression: key, rightExpression: NSExpression(forVariable: variable),
            modifier: .direct, type: .greaterThan, options: [])
        let compound = NSCompoundPredicate(andPredicateWithSubpredicates: [comparison, other])
        return compound.withSubstitutionVariables(bindings)
    }
    r.record("compiles", true)
}
