// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_CALayerContentsGravity_topLeft(_ r: Recorder) {
    let _: () -> CALayerContentsGravity = { CALayerContentsGravity.topLeft }
    r.record("compiled", true)
}
