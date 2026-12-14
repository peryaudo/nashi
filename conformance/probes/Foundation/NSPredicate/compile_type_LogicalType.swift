// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_type_LogicalType(_ r: Recorder) {
    let _: NSCompoundPredicate.LogicalType.Type = NSCompoundPredicate.LogicalType.self
    r.record("compiles", true)
}
