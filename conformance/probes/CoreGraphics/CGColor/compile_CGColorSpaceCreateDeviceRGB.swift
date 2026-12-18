// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceCreateDeviceRGB().
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceCreateDeviceRGB(_ r: Recorder) {
    let _: () -> CGColorSpace = CGColorSpaceCreateDeviceRGB
    r.record("compiled", true)
}
