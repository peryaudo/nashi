// SPDX-License-Identifier: Apache-2.0
// O1: the rawValue of NSSortOptions.concurrent and .stable.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_o1_sort_raw(_ r: Recorder) {
    r.record("concurrent", NSSortOptions.concurrent.rawValue)
    r.record("stable", NSSortOptions.stable.rawValue)
}
