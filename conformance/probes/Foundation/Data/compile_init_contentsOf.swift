// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(contentsOf:options:) throws, the options defaulted.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_contentsOf(_ r: Recorder) {
    let f: (URL, Data.ReadingOptions) throws -> Data = Data.init(contentsOf:options:)
    let g: (URL) throws -> Data = { try Data(contentsOf: $0) }
    _ = (f, g)
    r.record("compiles", true)
}
