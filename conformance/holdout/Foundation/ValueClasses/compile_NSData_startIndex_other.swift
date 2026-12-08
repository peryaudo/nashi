// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.startIndex in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_startIndex_other(_ r: Recorder) {
    let f: KeyPath<NSData, Int> = \NSData.startIndex
    _ = f
    r.record("compiled", true)
}
