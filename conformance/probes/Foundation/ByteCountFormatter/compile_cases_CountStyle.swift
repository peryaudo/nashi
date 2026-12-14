// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_cases_CountStyle(_ r: Recorder) {
    let values: [ByteCountFormatter.CountStyle] = [.file, .memory, .decimal, .binary]
    _ = values
    r.record("compiled", true)
}
