// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate:NSCoding.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_NSCoding<T: NSCoding>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_NSCoding(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_NSCoding(NSComparisonPredicate.self)
    r.record("compiles", true)
}
