// SPDX-License-Identifier: Apache-2.0
// Compile probe for the method signature.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_jsonObject_with_stream_options(_ r: Recorder) {
    let method: (InputStream, JSONSerialization.ReadingOptions) throws -> Any = JSONSerialization.jsonObject(with:options:)
    _ = method
    r.record("compiled", true)
}
