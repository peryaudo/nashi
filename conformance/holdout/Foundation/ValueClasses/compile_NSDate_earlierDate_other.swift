// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.earlierDate(_:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_earlierDate_other(_ r: Recorder) {
    let f: (NSDate) -> (Date) -> Date = NSDate.earlierDate(_:)
    _ = f
    r.record("compiled", true)
}
