// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.now: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_now(_ r: Recorder) {
    let f: () -> Date = { NSDate.now }
    _ = f
    r.record("compiled", true)
}
