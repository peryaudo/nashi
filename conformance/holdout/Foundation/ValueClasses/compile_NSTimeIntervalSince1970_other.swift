// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTimeIntervalSince1970 in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSTimeIntervalSince1970_other(_ r: Recorder) {
    let f: TimeInterval = NSTimeIntervalSince1970 + 0
    _ = f
    r.record("compiled", true)
}
