// SPDX-License-Identifier: Apache-2.0
// T3: the raw values of the two mutability options and of the empty set.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t3_option_raw_values(_ r: Recorder) {
    r.record("mutableContainers", PropertyListSerialization.MutabilityOptions.mutableContainers.rawValue)
    r.record("mutableContainersAndLeaves", PropertyListSerialization.MutabilityOptions.mutableContainersAndLeaves.rawValue)
    r.record("empty", (PropertyListSerialization.ReadOptions() as PropertyListSerialization.MutabilityOptions).rawValue)
}
