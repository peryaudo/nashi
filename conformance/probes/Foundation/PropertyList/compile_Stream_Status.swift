// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.Status: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_Status(_ r: Recorder) {
    let s: Stream.Status = Stream.Status(rawValue: 0)!
    let v: UInt = s.rawValue
    _ = v
    r.record("compiled", true)
}
