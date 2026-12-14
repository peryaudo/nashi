// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.LogicalType.rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_LogicalType_rawValue(_ r: Recorder) {
    let _: (NSCompoundPredicate.LogicalType) -> UInt = { $0.rawValue }
    r.record("compiles", true)
}
