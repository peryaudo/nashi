// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(base64Encoded:options:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_base64Encoded_options_string_other(_ r: Recorder) {
    let f: (String, NSData.Base64DecodingOptions) -> NSData? = NSData.init(base64Encoded:options:)
    _ = f
    r.record("compiled", true)
}
