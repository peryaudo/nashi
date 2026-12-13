// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_Stream(_ r: Recorder) {
    let type: AnyObject.Type = Stream.self
    _ = type
    r.record("compiled", true)
}
