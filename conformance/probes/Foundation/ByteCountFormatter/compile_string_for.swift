// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_string_for(_ r: Recorder) {
    let method: (ByteCountFormatter) -> (Any?) -> String? = ByteCountFormatter.string(for:)
    _ = method
    r.record("compiled", true)
}
