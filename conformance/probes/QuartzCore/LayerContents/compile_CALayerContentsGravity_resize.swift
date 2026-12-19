// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_CALayerContentsGravity_resize(_ r: Recorder) {
    let _: () -> CALayerContentsGravity = { CALayerContentsGravity.resize }
    r.record("compiled", true)
}
