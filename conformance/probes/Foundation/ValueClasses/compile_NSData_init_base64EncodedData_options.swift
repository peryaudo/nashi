// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(base64EncodedData:options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_base64EncodedData_options(_ r: Recorder) {
    let f: (Data, NSData.Base64DecodingOptions) -> NSData? = { NSData(base64EncodedData: $0, options: $1) }
    _ = f
    r.record("compiled", true)
}
