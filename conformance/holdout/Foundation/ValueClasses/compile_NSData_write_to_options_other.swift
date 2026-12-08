// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.write(to:options:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_write_to_options_other(_ r: Recorder) {
    let f: (NSData) -> (URL, NSData.WritingOptions) throws -> Void = NSData.write(to:options:)
    _ = f
    r.record("compiled", true)
}
