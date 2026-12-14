// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSPredicate.evaluate(with:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_evaluate_with(_ r: Recorder) {
    let _: (NSPredicate) -> (Any?) -> Bool = NSPredicate.evaluate(with:)
    r.record("compiles", true)
}
