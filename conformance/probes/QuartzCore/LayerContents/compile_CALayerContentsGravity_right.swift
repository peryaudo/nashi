// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_CALayerContentsGravity_right(_ r: Recorder) {
    let _: () -> CALayerContentsGravity = { CALayerContentsGravity.right }
    r.record("compiled", true)
}
