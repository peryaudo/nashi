// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_type_Stream(_ r: Recorder) {
    let t: Stream.Type = Stream.self
    _ = t
    r.record("compiled", true)
}
