// SPDX-License-Identifier: Apache-2.0
// Compile probe: encode(_:) is generic over Encodable, throws, and returns Data.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_encode(_ r: Recorder) {
    func call<T: Encodable>(_ e: JSONEncoder, _ v: T) throws -> Data { try e.encode(v) }
    let f: (JSONEncoder, [Int]) throws -> Data = call
    _ = f
    r.record("compiles", true)
}
