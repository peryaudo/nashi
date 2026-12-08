// SPDX-License-Identifier: Apache-2.0
// Compile probe: a Data value converts to NSData with as.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_bridge_as_NSData(_ r: Recorder) {
    let f: (Data) -> NSData = { $0 as NSData }
    _ = f
    r.record("compiles", true)
}
