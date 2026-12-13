// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_beginActivity(_ r: Recorder) {
    let f: (ProcessInfo) -> (ProcessInfo.ActivityOptions, String) -> NSObjectProtocol = { p in { o, s in p.beginActivity(options: o, reason: s) } }
    _ = f
    r.record("compiled", true)
}
