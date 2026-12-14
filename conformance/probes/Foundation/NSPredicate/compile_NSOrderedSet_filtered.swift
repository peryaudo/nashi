// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSOrderedSet.filtered(using:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_NSOrderedSet_filtered(_ r: Recorder) {
    let _: (NSOrderedSet) -> (NSPredicate) -> NSOrderedSet = NSOrderedSet.filtered(using:)
    r.record("compiles", true)
}
