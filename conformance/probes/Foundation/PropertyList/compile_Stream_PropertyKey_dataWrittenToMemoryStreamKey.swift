// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.PropertyKey.dataWrittenToMemoryStreamKey: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_PropertyKey_dataWrittenToMemoryStreamKey(_ r: Recorder) {
    let k: Stream.PropertyKey = Stream.PropertyKey.dataWrittenToMemoryStreamKey
    _ = k
    r.record("compiled", true)
}
