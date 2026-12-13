// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.Status.atEnd: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_Status_atEnd(_ r: Recorder) {
    let s: Stream.Status = Stream.Status.atEnd
    _ = s
    r.record("compiled", true)
}
