// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.isEqual(to:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_isEqual_to_other(_ r: Recorder) {
    let f: (NSData) -> (Data) -> Bool = NSData.isEqual(to:)
    _ = f
    r.record("compiled", true)
}
