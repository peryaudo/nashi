// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_init_block(_ r: Recorder) {
    let f: (@escaping @Sendable () -> Void) -> Thread = Thread.init(block:)
    _ = f
    r.record("compiled", true)
}
