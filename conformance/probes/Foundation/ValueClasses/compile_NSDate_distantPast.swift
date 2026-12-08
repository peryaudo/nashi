// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.distantPast: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_distantPast(_ r: Recorder) {
    let f: () -> Date = { NSDate.distantPast }
    _ = f
    r.record("compiled", true)
}
