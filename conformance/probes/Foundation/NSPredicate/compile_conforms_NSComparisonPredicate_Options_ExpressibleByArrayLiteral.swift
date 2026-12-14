// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate.Options:ExpressibleByArrayLiteral.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_Options_ExpressibleByArrayLiteral<T: ExpressibleByArrayLiteral>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_Options_ExpressibleByArrayLiteral(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_Options_ExpressibleByArrayLiteral(NSComparisonPredicate.Options.self)
    r.record("compiles", true)
}
