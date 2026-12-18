// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceCreateDeviceGray().
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceCreateDeviceGray(_ r: Recorder) {
    let _: () -> CGColorSpace = CGColorSpaceCreateDeviceGray
    r.record("compiled", true)
}
