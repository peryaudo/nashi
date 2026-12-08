// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.WriteOptions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_type_WriteOptions(_ r: Recorder) {
    let o: PropertyListSerialization.WriteOptions = 0
    let i: Int = o
    _ = i
    r.record("compiled", true)
}
