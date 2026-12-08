// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.laterDate(_:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_laterDate_other(_ r: Recorder) {
    let f: (NSDate) -> (Date) -> Date = NSDate.laterDate(_:)
    _ = f
    r.record("compiled", true)
}
