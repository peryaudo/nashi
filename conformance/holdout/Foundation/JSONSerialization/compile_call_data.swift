// SPDX-License-Identifier: Apache-2.0
// Compile probe of a direct call of JSONSerialization.data(withJSONObject:options:) with a typed result.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_call_data(_ r: Recorder) {
    func call(_ object: Any) throws {
        let data: Data = try JSONSerialization.data(withJSONObject: object, options: [])
        _ = data
    }
    _ = call
    r.record("compiled", true)
}
