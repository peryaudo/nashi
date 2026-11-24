// SPDX-License-Identifier: Apache-2.0
// Compile probe: Data.SearchOptions is NSData.SearchOptions.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_typealias_SearchOptions(_ r: Recorder) {
    let a: (Data.SearchOptions) -> NSData.SearchOptions = { $0 }
    let b: (NSData.SearchOptions) -> Data.SearchOptions = { $0 }
    _ = (a, b)
    r.record("compiles", true)
}
