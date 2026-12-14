// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSMutableArray.filter(using:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_NSMutableArray_filter(_ r: Recorder) {
    let _: (NSMutableArray) -> (NSPredicate) -> Void = NSMutableArray.filter(using:)
    r.record("compiles", true)
}
