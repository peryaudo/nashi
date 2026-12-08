// SPDX-License-Identifier: Apache-2.0
// V5: setValue(_:forKey: zzz) on an empty set, where no member is asked: that the call returns.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_v5_setvalue_unknown_empty(_ r: Recorder) {
    NSSet().setValue(7, forKey: "zzz")
    r.record("returned", true)
}
