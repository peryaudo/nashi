// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate:NSCopying.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_NSCopying<T: NSCopying>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_NSCopying(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_NSCopying(NSComparisonPredicate.self)
    r.record("compiles", true)
}
