// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType.and.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_LogicalType_and(_ r: Recorder) {
    let _: NSCompoundPredicate.LogicalType = NSCompoundPredicate.LogicalType.and
    r.record("compiles", true)
}
