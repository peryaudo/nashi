// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_string_from(_ r: Recorder) {
    let method: (ByteCountFormatter) -> (Measurement<UnitInformationStorage>) -> String = ByteCountFormatter.string(from:)
    _ = method
    r.record("compiled", true)
}
