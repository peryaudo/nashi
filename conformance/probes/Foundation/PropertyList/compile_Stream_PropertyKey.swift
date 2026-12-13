// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.PropertyKey: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_PropertyKey(_ r: Recorder) {
    let t: Stream.PropertyKey.Type = Stream.PropertyKey.self
    let k: Stream.PropertyKey = Stream.PropertyKey(rawValue: "x")
    _ = (t, k)
    r.record("compiled", true)
}
