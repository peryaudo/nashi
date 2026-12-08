// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(contentsOf:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_contentsOf_other(_ r: Recorder) {
    let f: (URL) -> NSData? = NSData.init(contentsOf:)
    _ = f
    r.record("compiled", true)
}
