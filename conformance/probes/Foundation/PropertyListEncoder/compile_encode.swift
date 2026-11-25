// SPDX-License-Identifier: Apache-2.0
// Compile probe: encode(_:) takes any Encodable value, throws, and returns Data.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_compile_encode(_ r: Recorder) {
    func call<Value: Encodable>(_ e: PropertyListEncoder, _ v: Value) throws -> Data {
        try e.encode(v)
    }
    let f: (PropertyListEncoder, [Int]) throws -> Data = call
    _ = f
    r.record("compiles", true)
}
