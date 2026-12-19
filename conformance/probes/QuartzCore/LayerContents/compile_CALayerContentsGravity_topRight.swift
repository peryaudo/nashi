// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_CALayerContentsGravity_topRight(_ r: Recorder) {
    let _: () -> CALayerContentsGravity = { CALayerContentsGravity.topRight }
    r.record("compiled", true)
}
