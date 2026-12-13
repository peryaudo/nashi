// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.streamStatus: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_streamStatus(_ r: Recorder) {
    let k: KeyPath<Stream, Stream.Status> = \.streamStatus
    _ = k
    r.record("compiled", true)
}
