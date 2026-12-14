// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization.jsonObject(with:options:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_jsonObject_with_options(_ r: Recorder) {
    let f: (Data, JSONSerialization.ReadingOptions) throws -> Any = JSONSerialization.jsonObject(with:options:)
    _ = f
    r.record("compiled", true)
}
