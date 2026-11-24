// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Behavior_equality(_ r: Recorder) {
    let a = DateFormatter.Behavior.behavior10_4
    let b = DateFormatter.Behavior.behavior10_4
    let c = DateFormatter.Behavior.default
    r.record("sameCase", a == b)
    r.record("otherCase", a == c)
    r.record("notEqual", a != c)
}
