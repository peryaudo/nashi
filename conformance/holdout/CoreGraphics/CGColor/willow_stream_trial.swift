// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_willow_stream_trial(_ r: Recorder) {
    let first = CGColorSpace(name: CGColorSpace.extendedGray)!
    let second = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    r.record("equal", first == second)
    r.record("setCount", Set([first, second]).count)
}
