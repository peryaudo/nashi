// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization.data(withJSONObject:options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_JSONSerialization_data_withJSONObject_options(_ r: Recorder) {
    let f: (Any, JSONSerialization.WritingOptions) throws -> Data = JSONSerialization.data(withJSONObject:options:)
    _ = f
    r.record("compiled", true)
}
