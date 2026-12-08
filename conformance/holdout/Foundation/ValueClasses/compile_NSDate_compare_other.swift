// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.compare(_:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_compare_other(_ r: Recorder) {
    let f: (NSDate) -> (Date) -> ComparisonResult = NSDate.compare(_:)
    _ = f
    r.record("compiled", true)
}
