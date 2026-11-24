// SPDX-License-Identifier: Apache-2.0
// Compile probe: init?(base64Encoded:options:) with a String, the options defaulted.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_base64Encoded_string(_ r: Recorder) {
    let f: (String, Data.Base64DecodingOptions) -> Data? = Data.init(base64Encoded:options:)
    let g: (String) -> Data? = { Data(base64Encoded: $0) }
    _ = (f, g)
    r.record("compiles", true)
}
