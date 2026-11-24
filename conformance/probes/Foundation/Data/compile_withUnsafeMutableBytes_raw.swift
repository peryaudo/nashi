// SPDX-License-Identifier: Apache-2.0
// Compile probe: withUnsafeMutableBytes(_:) with a raw buffer pointer rethrows what its closure throws.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_withUnsafeMutableBytes_raw(_ r: Recorder) {
    func call<ResultType>(_ d: inout Data, _ body: (UnsafeMutableRawBufferPointer) throws -> ResultType) rethrows -> ResultType {
        try d.withUnsafeMutableBytes(body)
    }
    let f: (inout Data) -> Int = { d in call(&d) { (b: UnsafeMutableRawBufferPointer) in b.count } }
    _ = f
    r.record("compiles", true)
}
