// SPDX-License-Identifier: Apache-2.0
// T4: MutabilityOptions(rawValue: 16): the raw value read back (kept or masked).
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t4_rawValue_16_other(_ r: Recorder) {
    let o = PropertyListSerialization.MutabilityOptions(rawValue: 16)
    r.record("raw_back", o.rawValue)
    r.record("contains_containers", o.contains(.mutableContainers))
    r.record("contains_leaves", o.contains(.mutableContainersAndLeaves))
}
