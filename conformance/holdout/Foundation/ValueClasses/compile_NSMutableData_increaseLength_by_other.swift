// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.increaseLength(by:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_increaseLength_by_other(_ r: Recorder) {
    let f: (NSMutableData) -> (Int) -> Void = NSMutableData.increaseLength(by:)
    _ = f
    r.record("compiled", true)
}
