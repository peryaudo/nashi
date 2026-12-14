// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.evaluate(with:substitutionVariables:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_evaluate_with_substitutionVariables(_ r: Recorder) {
    let _: (NSPredicate) -> (Any?, [String : Any]?) -> Bool = NSPredicate.evaluate(with:substitutionVariables:)
    r.record("compiles", true)
}
