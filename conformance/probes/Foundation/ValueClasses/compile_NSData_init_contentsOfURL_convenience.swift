// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(contentsOfURL:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_contentsOfURL_convenience(_ r: Recorder) {
    // The convenience form, as a subclass inherits it.
    let f: (URL) -> NSMutableData? = { NSMutableData(contentsOfURL: $0) }
    _ = f
    r.record("compiled", true)
}
