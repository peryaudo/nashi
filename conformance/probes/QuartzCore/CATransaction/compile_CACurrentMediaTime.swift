// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransaction_compile_CACurrentMediaTime(_ r: Recorder) {
    let _: () -> CFTimeInterval = CACurrentMediaTime
    r.record("compiled", true)
}
