// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(base64Encoded:options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_base64Encoded_options_string(_ r: Recorder) {
    let f: (String, NSData.Base64DecodingOptions) -> NSData? = { NSData(base64Encoded: $0, options: $1) }
    _ = f
    r.record("compiled", true)
}
