// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_init(_ r: Recorder) {
    let _: () -> CALayer = { CALayer() }
    r.record("compiled", true)
}
