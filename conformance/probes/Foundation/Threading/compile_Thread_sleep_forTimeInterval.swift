// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_sleep_forTimeInterval(_ r: Recorder) {
    let f: (TimeInterval) -> Void = Thread.sleep(forTimeInterval:)
    _ = f
    r.record("compiled", true)
}
