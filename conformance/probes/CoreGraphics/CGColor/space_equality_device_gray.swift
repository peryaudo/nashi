// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_space_equality_device_gray(_ r: Recorder) {
    let first = CGColorSpaceCreateDeviceGray()
    let second = CGColorSpaceCreateDeviceGray()
    r.record("equal", first == second)
    r.record("hashEqual", first.hashValue == second.hashValue)
    r.record("identical", first === second)
    r.record("setCount", Set([first, second]).count)
}
