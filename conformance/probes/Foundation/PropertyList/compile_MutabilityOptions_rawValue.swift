// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.MutabilityOptions.rawValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_MutabilityOptions_rawValue(_ r: Recorder) {
    let k: KeyPath<PropertyListSerialization.MutabilityOptions, UInt> = \.rawValue
    _ = k
    r.record("compiled", true)
}
