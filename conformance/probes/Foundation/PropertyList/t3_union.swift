// SPDX-License-Identifier: Apache-2.0
// T3: the raw value of the union of the two options.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t3_union(_ r: Recorder) {
    let u: PropertyListSerialization.MutabilityOptions = [.mutableContainers, .mutableContainersAndLeaves]
    r.record("union", u.rawValue)
    r.record("intersection", PropertyListSerialization.MutabilityOptions.mutableContainers.intersection(.mutableContainersAndLeaves).rawValue)
}
