// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType.not.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_LogicalType_not(_ r: Recorder) {
    let _: NSCompoundPredicate.LogicalType = NSCompoundPredicate.LogicalType.not
    r.record("compiles", true)
}
