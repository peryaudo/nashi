// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.init(type:subpredicates:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_compound_init_type(_ r: Recorder) {
    let _: (NSCompoundPredicate.LogicalType, [NSPredicate]) -> NSCompoundPredicate = NSCompoundPredicate.init(type:subpredicates:)
    r.record("compiles", true)
}
