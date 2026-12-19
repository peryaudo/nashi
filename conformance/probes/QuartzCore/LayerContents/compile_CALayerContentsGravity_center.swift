// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_CALayerContentsGravity_center(_ r: Recorder) {
    let _: () -> CALayerContentsGravity = { CALayerContentsGravity.center }
    r.record("compiled", true)
}
