// SPDX-License-Identifier: Apache-2.0
// Compile probe: Data.Base64DecodingOptions is NSData.Base64DecodingOptions.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_typealias_Base64DecodingOptions(_ r: Recorder) {
    let a: (Data.Base64DecodingOptions) -> NSData.Base64DecodingOptions = { $0 }
    let b: (NSData.Base64DecodingOptions) -> Data.Base64DecodingOptions = { $0 }
    _ = (a, b)
    r.record("compiles", true)
}
