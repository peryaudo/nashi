// SPDX-License-Identifier: Apache-2.0
// T4: MutabilityOptions(rawValue: UInt.max): the raw value read back (kept or masked).
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t4_rawValue_max(_ r: Recorder) {
    let o = PropertyListSerialization.MutabilityOptions(rawValue: UInt.max)
    r.record("raw_back", o.rawValue)
    r.record("contains_containers", o.contains(.mutableContainers))
    r.record("contains_leaves", o.contains(.mutableContainersAndLeaves))
}
