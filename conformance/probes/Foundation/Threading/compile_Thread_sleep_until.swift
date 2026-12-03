// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_sleep_until(_ r: Recorder) {
    let f: (Date) -> Void = Thread.sleep(until:)
    _ = f
    r.record("compiled", true)
}
