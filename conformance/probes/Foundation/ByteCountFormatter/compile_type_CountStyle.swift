// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_type_CountStyle(_ r: Recorder) {
    let type: ByteCountFormatter.CountStyle.Type = ByteCountFormatter.CountStyle.self
    _ = type
    r.record("compiled", true)
}
