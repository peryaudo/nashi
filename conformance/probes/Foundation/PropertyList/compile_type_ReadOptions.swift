// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.ReadOptions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_type_ReadOptions(_ r: Recorder) {
    let o: PropertyListSerialization.ReadOptions = []
    let m: PropertyListSerialization.MutabilityOptions = o
    _ = m
    r.record("compiled", true)
}
