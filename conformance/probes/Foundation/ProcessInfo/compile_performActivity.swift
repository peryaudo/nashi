// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_performActivity(_ r: Recorder) {
    let f: (ProcessInfo) -> (ProcessInfo.ActivityOptions, String, () -> Void) -> Void = { p in { o, s, b in p.performActivity(options: o, reason: s, using: b) } }
    _ = f
    r.record("compiled", true)
}
