// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.base64EncodedData(options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_base64EncodedData_options(_ r: Recorder) {
    let f: (NSData, NSData.Base64EncodingOptions) -> Data = { $0.base64EncodedData(options: $1) }
    _ = f
    r.record("compiled", true)
}
