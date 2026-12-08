// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(contentsOf:options:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_contentsOf_options_other(_ r: Recorder) {
    let f: (URL, NSData.ReadingOptions) throws -> NSData = NSData.init(contentsOf:options:)
    _ = f
    r.record("compiled", true)
}
