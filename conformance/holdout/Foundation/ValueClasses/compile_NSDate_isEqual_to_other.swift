// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.isEqual(to:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_isEqual_to_other(_ r: Recorder) {
    let f: (NSDate) -> (Date) -> Bool = NSDate.isEqual(to:)
    _ = f
    r.record("compiled", true)
}
