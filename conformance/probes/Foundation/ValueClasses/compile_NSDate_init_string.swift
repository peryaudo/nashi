// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate.init(string:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_init_string(_ r: Recorder) {
    let f: (String) -> NSDate? = { NSDate(string: $0) }
    _ = f
    r.record("compiled", true)
}
