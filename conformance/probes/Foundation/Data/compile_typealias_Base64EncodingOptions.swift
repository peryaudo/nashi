// SPDX-License-Identifier: Apache-2.0
// Compile probe: Data.Base64EncodingOptions is NSData.Base64EncodingOptions.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_typealias_Base64EncodingOptions(_ r: Recorder) {
    let a: (Data.Base64EncodingOptions) -> NSData.Base64EncodingOptions = { $0 }
    let b: (NSData.Base64EncodingOptions) -> Data.Base64EncodingOptions = { $0 }
    _ = (a, b)
    r.record("compiles", true)
}
