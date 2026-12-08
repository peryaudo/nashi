// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(contentsOfFile:options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_contentsOfFile_options(_ r: Recorder) {
    let f: (String, NSData.ReadingOptions) throws -> NSData = { try NSData(contentsOfFile: $0, options: $1) }
    _ = f
    r.record("compiled", true)
}
