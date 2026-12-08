// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.distantFuture: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_distantFuture(_ r: Recorder) {
    let f: () -> Date = { NSDate.distantFuture }
    _ = f
    r.record("compiled", true)
}
