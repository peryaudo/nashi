// SPDX-License-Identifier: Apache-2.0
// Compile probe: withUnsafeBytes(_:) with a raw buffer pointer, the requirement of ContiguousBytes, rethrows.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_withUnsafeBytes_raw(_ r: Recorder) {
    func call<R>(_ d: Data, _ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        try d.withUnsafeBytes(body)
    }
    let n: Int = call(Data()) { $0.count }
    r.record("count", n)
}
