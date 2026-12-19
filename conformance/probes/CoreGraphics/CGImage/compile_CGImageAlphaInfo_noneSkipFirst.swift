// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImageAlphaInfo_noneSkipFirst(_ r: Recorder) {
    let _: CGImageAlphaInfo = CGImageAlphaInfo.noneSkipFirst
    r.record("compiles", true)
}
