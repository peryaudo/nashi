// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_init_layer(_ r: Recorder) {
    let _: (Any) -> CALayer = { CALayer(layer: $0) }
    r.record("compiled", true)
}
