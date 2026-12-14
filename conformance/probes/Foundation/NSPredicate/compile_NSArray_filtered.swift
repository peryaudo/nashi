// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSArray.filtered(using:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_NSArray_filtered(_ r: Recorder) {
    let _: (NSArray) -> (NSPredicate) -> [Any] = NSArray.filtered(using:)
    r.record("compiles", true)
}
