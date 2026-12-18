// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_lake_shore_trial(_ r: Recorder) {
    let first = CGColor(gray: 0.27, alpha: 0.63)
    let second = CGColor(gray: 0.27, alpha: 0.62)
    r.record("equal", first == second)
    r.record("setCount", Set([first, second]).count)
}
