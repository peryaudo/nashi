// SPDX-License-Identifier: Apache-2.0
// V4: setValue(_:forKey:) on an empty set: that the call returns.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_v4_setvalue_empty_set(_ r: Recorder) {
    NSSet().setValue(7, forKey: "k")
    r.record("returned", true)
}
