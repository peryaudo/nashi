// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_performExpiringActivity(_ r: Recorder) {
    let f: (ProcessInfo) -> (String, @escaping @Sendable (Bool) -> Void) -> Void = { p in { s, b in p.performExpiringActivity(withReason: s, using: b) } }
    _ = f
    r.record("compiled", true)
}
