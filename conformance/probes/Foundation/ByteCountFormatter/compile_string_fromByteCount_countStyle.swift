// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_string_fromByteCount_countStyle(_ r: Recorder) {
    let make: (Int64, ByteCountFormatter.CountStyle) -> String = ByteCountFormatter.string(fromByteCount:countStyle:)
    _ = make
    r.record("compiled", true)
}
