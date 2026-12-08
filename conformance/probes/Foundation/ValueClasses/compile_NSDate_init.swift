// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_init(_ r: Recorder) {
    let f: () -> NSDate = { NSDate() }
    _ = f
    r.record("compiled", true)
}
