// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerationOptions.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerationOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSEnumerationOptions = NSEnumerationOptions.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
