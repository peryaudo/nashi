// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_LogicalType_rawValue(_ r: Recorder) {
    let _: (UInt) -> NSCompoundPredicate.LogicalType? = NSCompoundPredicate.LogicalType.init(rawValue:)
    r.record("compiles", true)
}
