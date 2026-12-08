// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.mutableBytes in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_mutableBytes_other(_ r: Recorder) {
    let f: KeyPath<NSMutableData, UnsafeMutableRawPointer> = \NSMutableData.mutableBytes
    _ = f
    r.record("compiled", true)
}
