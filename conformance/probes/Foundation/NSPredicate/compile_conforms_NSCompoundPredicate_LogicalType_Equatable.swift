// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType:Equatable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_LogicalType_Equatable<T: Equatable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_LogicalType_Equatable(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_LogicalType_Equatable(NSCompoundPredicate.LogicalType.self)
    r.record("compiles", true)
}
