// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_space_equality_extended_gray(_ r: Recorder) {
    let first = CGColorSpace(name: CGColorSpace.extendedGray)!
    let second = CGColorSpace(name: CGColorSpace.extendedGray)!
    r.record("equal", first == second)
    r.record("hashEqual", first.hashValue == second.hashValue)
    r.record("identical", first === second)
    r.record("setCount", Set([first, second]).count)
}
