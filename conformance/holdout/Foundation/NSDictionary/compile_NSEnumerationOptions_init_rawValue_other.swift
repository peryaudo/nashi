// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerationOptions.init(rawValue:), in another form than the public probe compile_NSEnumerationOptions_init_rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerationOptions_init_rawValue_other(_ r: Recorder) {
    let value: NSEnumerationOptions = NSEnumerationOptions(rawValue: 2)
    _ = value
    r.record("compiled", true)
}
