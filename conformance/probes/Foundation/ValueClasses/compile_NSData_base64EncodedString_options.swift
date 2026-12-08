// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.base64EncodedString(options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_base64EncodedString_options(_ r: Recorder) {
    let f: (NSData, NSData.Base64EncodingOptions) -> String = { $0.base64EncodedString(options: $1) }
    _ = f
    r.record("compiled", true)
}
