// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate:Hashable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Hashable<T: Hashable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Hashable(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Hashable(NSComparisonPredicate.self)
    r.record("compiles", true)
}
