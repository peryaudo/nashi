// SPDX-License-Identifier: Apache-2.0
// Compile probe: the deprecated withUnsafeMutableBytes(_:) with a typed pointer of any content type.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_withUnsafeMutableBytes_typed(_ r: Recorder) {
    func call<ResultType, ContentType>(_ d: inout Data, _ body: (UnsafeMutablePointer<ContentType>) throws -> ResultType) rethrows -> ResultType {
        try d.withUnsafeMutableBytes(body)
    }
    let f: (inout Data) -> Void = { d in call(&d) { (p: UnsafeMutablePointer<UInt16>) in p.pointee = 1 } }
    _ = f
    r.record("compiles", true)
}
