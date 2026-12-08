// SPDX-License-Identifier: Apache-2.0
// E6: for-in over an empty set: the number of elements.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_e6_for_in_empty(_ r: Recorder) {
    var n = 0
    for _ in NSSet() { n += 1 }
    r.record("elements", n)
}
