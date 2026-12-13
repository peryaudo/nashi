// SPDX-License-Identifier: Apache-2.0
// A1: the union of two options holds both and its raw value.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a1_option_union(_ r: Recorder) {
    typealias O = ProcessInfo.ActivityOptions
    let u = O.userInteractive.union(.latencyCritical)
    r.record("raw", String(u.rawValue))
    r.record("has_first", u.contains(.userInteractive))
    r.record("has_second", u.contains(.latencyCritical))
    r.record("has_other", u.contains(.background))
}
