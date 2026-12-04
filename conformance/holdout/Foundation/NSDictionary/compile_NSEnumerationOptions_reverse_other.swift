// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerationOptions.reverse, in another form than the public probe compile_NSEnumerationOptions_reverse.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerationOptions_reverse_other(_ r: Recorder) {
    let value: NSEnumerationOptions = [.reverse]
    _ = value
    r.record("compiled", true)
}
