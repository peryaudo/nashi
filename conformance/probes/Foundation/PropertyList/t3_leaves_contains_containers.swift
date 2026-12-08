// SPDX-License-Identifier: Apache-2.0
// T3: whether mutableContainersAndLeaves contains mutableContainers, and the reverse.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t3_leaves_contains_containers(_ r: Recorder) {
    r.record("leaves_contains_containers", PropertyListSerialization.MutabilityOptions.mutableContainersAndLeaves.contains(.mutableContainers))
    r.record("containers_contains_leaves", PropertyListSerialization.MutabilityOptions.mutableContainers.contains(.mutableContainersAndLeaves))
}
