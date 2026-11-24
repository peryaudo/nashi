// SPDX-License-Identifier: Apache-2.0
// Compile probe: write(to:options:) throws, the options defaulted.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_write(_ r: Recorder) {
    let f: (Data, URL, Data.WritingOptions) throws -> Void = { try $0.write(to: $1, options: $2) }
    let g: (Data, URL) throws -> Void = { try $0.write(to: $1) }
    _ = (f, g)
    r.record("compiles", true)
}
