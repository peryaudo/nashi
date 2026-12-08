// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.MutabilityOptions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_type_MutabilityOptions(_ r: Recorder) {
    let o: PropertyListSerialization.MutabilityOptions = PropertyListSerialization.MutabilityOptions()
    _ = o
    r.record("compiled", true)
}
