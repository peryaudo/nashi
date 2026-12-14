// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType.or.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_LogicalType_or(_ r: Recorder) {
    let _: NSCompoundPredicate.LogicalType = NSCompoundPredicate.LogicalType.or
    r.record("compiles", true)
}
