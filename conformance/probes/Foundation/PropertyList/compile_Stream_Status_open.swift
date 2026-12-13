// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.Status.open: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_Status_open(_ r: Recorder) {
    let s: Stream.Status = Stream.Status.open
    _ = s
    r.record("compiled", true)
}
