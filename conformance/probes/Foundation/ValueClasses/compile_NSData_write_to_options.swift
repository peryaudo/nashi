// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.write(to:options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_write_to_options(_ r: Recorder) {
    let f: (NSData, URL, NSData.WritingOptions) throws -> Void = { try $0.write(to: $1, options: $2) }
    _ = f
    r.record("compiled", true)
}
