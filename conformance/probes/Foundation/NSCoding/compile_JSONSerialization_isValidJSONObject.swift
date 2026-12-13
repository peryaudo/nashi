// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization.isValidJSONObject(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_JSONSerialization_isValidJSONObject(_ r: Recorder) {
    let f: (Any) -> Bool = JSONSerialization.isValidJSONObject(_:)
    _ = f
    r.record("compiled", true)
}
