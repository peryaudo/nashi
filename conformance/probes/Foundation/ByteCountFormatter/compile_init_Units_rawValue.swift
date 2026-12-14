// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_init_Units_rawValue(_ r: Recorder) {
    let make: (UInt) -> ByteCountFormatter.Units = ByteCountFormatter.Units.init(rawValue:)
    _ = make
    r.record("compiled", true)
}
