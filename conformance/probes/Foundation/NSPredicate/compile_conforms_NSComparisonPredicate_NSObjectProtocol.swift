// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSComparisonPredicate:NSObjectProtocol.
import Foundation
import ProbeKit

private func require_compile_conforms_NSComparisonPredicate_NSObjectProtocol<T: NSObjectProtocol>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSComparisonPredicate_NSObjectProtocol(_ r: Recorder) {
    require_compile_conforms_NSComparisonPredicate_NSObjectProtocol(NSComparisonPredicate.self)
    r.record("compiles", true)
}
