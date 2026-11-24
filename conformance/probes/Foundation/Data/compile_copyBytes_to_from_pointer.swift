// SPDX-License-Identifier: Apache-2.0
// Compile probe: copyBytes(to:from:) with a pointer and a Range of indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_copyBytes_to_from_pointer(_ r: Recorder) {
    let f: (Data, UnsafeMutablePointer<UInt8>, Range<Data.Index>) -> Void = { $0.copyBytes(to: $1, from: $2) }
    _ = f
    r.record("compiles", true)
}
