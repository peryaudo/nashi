// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSMutableSet.filter(using:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_NSMutableSet_filter(_ r: Recorder) {
    let _: (NSMutableSet) -> (NSPredicate) -> Void = NSMutableSet.filter(using:)
    r.record("compiles", true)
}
