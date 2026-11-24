// SPDX-License-Identifier: Apache-2.0
// Compile probe: the deprecated enumerateBytes(_:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_enumerateBytes(_ r: Recorder) {
    let f: (Data, (UnsafeBufferPointer<UInt8>, Data.Index, inout Bool) -> Void) -> Void = { $0.enumerateBytes($1) }
    _ = f
    r.record("compiles", true)
}
