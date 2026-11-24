// SPDX-License-Identifier: Apache-2.0
// Compile probe: Data.ReadingOptions is NSData.ReadingOptions.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_typealias_ReadingOptions(_ r: Recorder) {
    let a: (Data.ReadingOptions) -> NSData.ReadingOptions = { $0 }
    let b: (NSData.ReadingOptions) -> Data.ReadingOptions = { $0 }
    _ = (a, b)
    r.record("compiles", true)
}
