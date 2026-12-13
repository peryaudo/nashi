// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.PropertyKey.rawValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_PropertyKey_rawValue(_ r: Recorder) {
    let s: String = Stream.PropertyKey(rawValue: "x").rawValue
    _ = s
    r.record("compiled", true)
}
