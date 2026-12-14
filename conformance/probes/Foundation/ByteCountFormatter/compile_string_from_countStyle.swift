// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_string_from_countStyle(_ r: Recorder) {
    let make: (Measurement<UnitInformationStorage>, ByteCountFormatter.CountStyle) -> String = ByteCountFormatter.string(from:countStyle:)
    _ = make
    r.record("compiled", true)
}
