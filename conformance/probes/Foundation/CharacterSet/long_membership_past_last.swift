// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_long_membership_past_last(_ r: Recorder) {
    let set = NSCharacterSet(charactersIn: "a")
    r.record("isMember", set.longCharacterIsMember(1114112))
}
