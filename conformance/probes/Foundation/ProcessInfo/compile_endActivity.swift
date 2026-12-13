// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_endActivity(_ r: Recorder) {
    let f: (ProcessInfo) -> (NSObjectProtocol) -> Void = { p in { t in p.endActivity(t) } }
    _ = f
    r.record("compiled", true)
}
