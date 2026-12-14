// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSMutableOrderedSet.filter(using:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_NSMutableOrderedSet_filter(_ r: Recorder) {
    let _: (NSMutableOrderedSet) -> (NSPredicate) -> Void = NSMutableOrderedSet.filter(using:)
    r.record("compiles", true)
}
