// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListSerialization.MutabilityOptions.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_MutabilityOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> PropertyListSerialization.MutabilityOptions = PropertyListSerialization.MutabilityOptions.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
