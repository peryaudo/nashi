// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate:NSSecureCoding.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_NSSecureCoding<T: NSSecureCoding>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_NSSecureCoding(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_NSSecureCoding(NSComparisonPredicate.self)
    r.record("compiles", true)
}
