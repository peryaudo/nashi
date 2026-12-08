// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.write(toFile:options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_write_toFile_options(_ r: Recorder) {
    let f: (NSData, String, NSData.WritingOptions) throws -> Void = { try $0.write(toFile: $1, options: $2) }
    _ = f
    r.record("compiled", true)
}
