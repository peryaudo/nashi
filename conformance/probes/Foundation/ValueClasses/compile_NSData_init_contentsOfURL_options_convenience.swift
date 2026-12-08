// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(contentsOfURL:options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_contentsOfURL_options_convenience(_ r: Recorder) {
    // The convenience form, as a subclass inherits it.
    let f: (URL, NSData.ReadingOptions) throws -> NSMutableData = { try NSMutableData(contentsOfURL: $0, options: $1) }
    _ = f
    r.record("compiled", true)
}
