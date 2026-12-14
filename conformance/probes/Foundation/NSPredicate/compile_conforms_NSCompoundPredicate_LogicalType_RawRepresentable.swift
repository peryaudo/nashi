// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType:RawRepresentable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_LogicalType_RawRepresentable<T: RawRepresentable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_LogicalType_RawRepresentable(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_LogicalType_RawRepresentable(NSCompoundPredicate.LogicalType.self)
    r.record("compiles", true)
}
