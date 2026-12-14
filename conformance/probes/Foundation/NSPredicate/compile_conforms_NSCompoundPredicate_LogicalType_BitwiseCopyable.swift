// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType:BitwiseCopyable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_LogicalType_BitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_LogicalType_BitwiseCopyable(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_LogicalType_BitwiseCopyable(NSCompoundPredicate.LogicalType.self)
    r.record("compiles", true)
}
