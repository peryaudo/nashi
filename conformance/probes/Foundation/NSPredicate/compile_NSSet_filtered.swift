// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSSet.filtered(using:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_NSSet_filtered(_ r: Recorder) {
    let _: (NSSet) -> (NSPredicate) -> Set<AnyHashable> = NSSet.filtered(using:)
    r.record("compiles", true)
}
