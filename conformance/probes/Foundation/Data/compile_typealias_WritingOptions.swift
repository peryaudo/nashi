// SPDX-License-Identifier: Apache-2.0
// Compile probe: Data.WritingOptions is NSData.WritingOptions.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_typealias_WritingOptions(_ r: Recorder) {
    let a: (Data.WritingOptions) -> NSData.WritingOptions = { $0 }
    let b: (NSData.WritingOptions) -> Data.WritingOptions = { $0 }
    _ = (a, b)
    r.record("compiles", true)
}
