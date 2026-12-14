// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.allowEvaluation().
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate_allowEvaluation(_ r: Recorder) {
    let _: (NSPredicate) -> () -> Void = NSPredicate.allowEvaluation()
    r.record("compiles", true)
}
