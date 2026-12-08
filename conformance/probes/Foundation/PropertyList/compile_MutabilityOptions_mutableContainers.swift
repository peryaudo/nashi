// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.MutabilityOptions.mutableContainers: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_MutabilityOptions_mutableContainers(_ r: Recorder) {
    let o: PropertyListSerialization.MutabilityOptions = PropertyListSerialization.MutabilityOptions.mutableContainers
    _ = o
    r.record("compiled", true)
}
