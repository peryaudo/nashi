// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.base64EncodedString(options:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_base64EncodedString_options_other(_ r: Recorder) {
    let f: (NSData) -> (NSData.Base64EncodingOptions) -> String = NSData.base64EncodedString(options:)
    _ = f
    r.record("compiled", true)
}
