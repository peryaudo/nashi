// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_init_Units(_ r: Recorder) {
    let make: () -> ByteCountFormatter.Units = ByteCountFormatter.Units.init
    _ = make
    r.record("compiled", true)
}
