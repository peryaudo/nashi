// SPDX-License-Identifier: Apache-2.0
// Compile probe: an NSData converts to Data with as.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_bridge_unconditional_from(_ r: Recorder) {
    let f: (NSData) -> Data = { $0 as Data }
    _ = f
    r.record("compiles", true)
}
