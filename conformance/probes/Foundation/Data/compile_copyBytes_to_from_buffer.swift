// SPDX-License-Identifier: Apache-2.0
// Compile probe: copyBytes(to:from:) with a buffer of any element type and an optional Range returns Int.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_copyBytes_to_from_buffer(_ r: Recorder) {
    func call<DestinationType>(_ d: Data, _ b: UnsafeMutableBufferPointer<DestinationType>, _ range: Range<Data.Index>?) -> Int {
        d.copyBytes(to: b, from: range)
    }
    let f: (Data, UnsafeMutableBufferPointer<Double>) -> Int = { call($0, $1, nil) }
    _ = f
    r.record("compiles", true)
}
