// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(base64EncodedString:options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_base64EncodedString_options(_ r: Recorder) {
    let f: (String, NSData.Base64DecodingOptions) -> NSData? = { NSData(base64EncodedString: $0, options: $1) }
    _ = f
    r.record("compiled", true)
}
