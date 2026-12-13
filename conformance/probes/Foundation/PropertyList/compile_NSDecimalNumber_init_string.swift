// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDecimalNumber.init(string:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_NSDecimalNumber_init_string(_ r: Recorder) {
    let f: (String?) -> NSDecimalNumber = NSDecimalNumber.init(string:)
    _ = f
    r.record("compiled", true)
}
