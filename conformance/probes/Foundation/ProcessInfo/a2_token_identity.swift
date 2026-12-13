// SPDX-License-Identifier: Apache-2.0
// A2: tokens of two beginActivity calls are distinct objects; the class name of a token.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a2_token_identity(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let t1 = p.beginActivity(options: [], reason: "probe one")
    let t2 = p.beginActivity(options: .userInitiated, reason: "probe two")
    r.record("distinct", (t1 as AnyObject) !== (t2 as AnyObject))
    r.record("type", String(describing: type(of: t1)))
    p.endActivity(t1)
    p.endActivity(t2)
}
