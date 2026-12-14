// SPDX-License-Identifier: Apache-2.0
// Compile probe of a direct call of JSONSerialization.jsonObject(with:options:) with a typed result.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_call_jsonObject(_ r: Recorder) {
    func call(_ data: Data) throws {
        let value: Any = try JSONSerialization.jsonObject(with: data, options: [])
        _ = value
    }
    _ = call
    r.record("compiled", true)
}
