// SPDX-License-Identifier: Apache-2.0
// Compile probe: copyBytes(to:count:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_copyBytes_to_count(_ r: Recorder) {
    let f: (Data, UnsafeMutablePointer<UInt8>, Int) -> Void = { $0.copyBytes(to: $1, count: $2) }
    _ = f
    r.record("compiles", true)
}
