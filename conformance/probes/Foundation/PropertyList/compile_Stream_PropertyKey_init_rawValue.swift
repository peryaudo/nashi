// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.PropertyKey.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_PropertyKey_init_rawValue(_ r: Recorder) {
    let k = Stream.PropertyKey(rawValue: "x")
    _ = k
    r.record("compiled", true)
}
