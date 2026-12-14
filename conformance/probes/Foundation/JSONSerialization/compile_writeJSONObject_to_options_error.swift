// SPDX-License-Identifier: Apache-2.0
// Compile probe for the method signature.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_writeJSONObject_to_options_error(_ r: Recorder) {
    let method: (Any, OutputStream, JSONSerialization.WritingOptions, NSErrorPointer) -> Int = JSONSerialization.writeJSONObject(_:to:options:error:)
    _ = method
    r.record("compiled", true)
}
