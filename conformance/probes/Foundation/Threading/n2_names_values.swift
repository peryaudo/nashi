// SPDX-License-Identifier: Apache-2.0
// N2: each of the three notification names equals the name made again from its rawValue, with the
// same hashValue, and the three are pairwise different.
import Foundation
import ProbeKit

func probe_Foundation_Threading_n2_names_values(_ r: Recorder) {
    let names: [NSNotification.Name] = [.NSThreadWillExit, .NSWillBecomeMultiThreaded, .NSDidBecomeSingleThreaded]
    r.record("equal_to_remade", names.map { NSNotification.Name(rawValue: $0.rawValue) == $0 })
    r.record("hash_equal_to_remade", names.map { NSNotification.Name(rawValue: $0.rawValue).hashValue == $0.hashValue })
    r.record("pairwise_different", names[0] != names[1] && names[0] != names[2] && names[1] != names[2])
}
