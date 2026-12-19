// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_type_CALayerContentsGravity(_ r: Recorder) {
    let _: CALayerContentsGravity.Type = CALayerContentsGravity.self
    r.record("compiled", true)
}
