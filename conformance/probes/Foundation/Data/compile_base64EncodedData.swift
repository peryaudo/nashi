// SPDX-License-Identifier: Apache-2.0
// Compile probe: base64EncodedData(options:), the options defaulted.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_base64EncodedData(_ r: Recorder) {
    let f: (Data, Data.Base64EncodingOptions) -> Data = { $0.base64EncodedData(options: $1) }
    let g: (Data) -> Data = { $0.base64EncodedData() }
    _ = (f, g)
    r.record("compiles", true)
}
