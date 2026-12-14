// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_type_Units(_ r: Recorder) {
    let type: ByteCountFormatter.Units.Type = ByteCountFormatter.Units.self
    _ = type
    r.record("compiled", true)
}
