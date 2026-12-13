// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.Status.writing: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_Status_writing(_ r: Recorder) {
    let s: Stream.Status = Stream.Status.writing
    _ = s
    r.record("compiled", true)
}
