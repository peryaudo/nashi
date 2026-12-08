// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.customPlaygroundQuickLook: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_customPlaygroundQuickLook(_ r: Recorder) {
    let f: (NSDate) -> PlaygroundQuickLook = { $0.customPlaygroundQuickLook }
    _ = f
    r.record("compiled", true)
}
