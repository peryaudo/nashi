// SPDX-License-Identifier: Apache-2.0
// Compile probe: base64EncodedString(options:), the options defaulted.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_base64EncodedString(_ r: Recorder) {
    let f: (Data, Data.Base64EncodingOptions) -> String = { $0.base64EncodedString(options: $1) }
    let g: (Data) -> String = { $0.base64EncodedString() }
    _ = (f, g)
    r.record("compiles", true)
}
