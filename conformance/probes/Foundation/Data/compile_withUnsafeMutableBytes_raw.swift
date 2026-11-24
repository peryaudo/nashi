// SPDX-License-Identifier: Apache-2.0
// Compile probe: withUnsafeMutableBytes(_:) with a raw buffer pointer throws exactly the body's error type.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_withUnsafeMutableBytes_raw(_ r: Recorder) {
    struct Refused: Error {}
    func call(_ d: inout Data) throws(Refused) -> Int {
        try d.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) throws(Refused) -> Int in b.count }
    }
    let f: (inout Data) throws(Refused) -> Int = { (d: inout Data) throws(Refused) -> Int in try call(&d) }
    _ = f
    r.record("compiles", true)
}
