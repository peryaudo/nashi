// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType:SendableMetatype.
import Foundation
import ProbeKit

private func require_compile_conforms_NSCompoundPredicate_LogicalType_SendableMetatype<T: SendableMetatype>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSCompoundPredicate_LogicalType_SendableMetatype(_ r: Recorder) {
    require_compile_conforms_NSCompoundPredicate_LogicalType_SendableMetatype(NSCompoundPredicate.LogicalType.self)
    r.record("compiles", true)
}
