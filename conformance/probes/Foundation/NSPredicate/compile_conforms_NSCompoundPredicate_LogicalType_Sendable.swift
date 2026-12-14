// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType:Sendable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_LogicalType_Sendable<T: Sendable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_LogicalType_Sendable(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_LogicalType_Sendable(NSCompoundPredicate.LogicalType.self)
    r.record("compiles", true)
}
