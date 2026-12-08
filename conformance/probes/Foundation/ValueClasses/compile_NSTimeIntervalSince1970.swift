// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTimeIntervalSince1970: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSTimeIntervalSince1970(_ r: Recorder) {
    let f: () -> Double = { NSTimeIntervalSince1970 }
    _ = f
    r.record("compiled", true)
}
