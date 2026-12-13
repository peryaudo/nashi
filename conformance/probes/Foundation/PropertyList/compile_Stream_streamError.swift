// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.streamError: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_streamError(_ r: Recorder) {
    let k: KeyPath<Stream, (any Error)?> = \.streamError
    _ = k
    r.record("compiled", true)
}
