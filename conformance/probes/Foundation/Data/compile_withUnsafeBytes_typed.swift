// SPDX-License-Identifier: Apache-2.0
// Compile probe: the deprecated withUnsafeBytes(_:) with a typed pointer of any content type.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_withUnsafeBytes_typed(_ r: Recorder) {
    func call<ResultType, ContentType>(_ d: Data, _ body: (UnsafePointer<ContentType>) throws -> ResultType) rethrows -> ResultType {
        try d.withUnsafeBytes(body)
    }
    let f: (Data) -> UInt16 = { d in call(d) { (p: UnsafePointer<UInt16>) in p.pointee } }
    _ = f
    r.record("compiles", true)
}
