// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.MutabilityOptions.mutableContainersAndLeaves: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_MutabilityOptions_mutableContainersAndLeaves(_ r: Recorder) {
    let o: PropertyListSerialization.MutabilityOptions = PropertyListSerialization.MutabilityOptions.mutableContainersAndLeaves
    _ = o
    r.record("compiled", true)
}
