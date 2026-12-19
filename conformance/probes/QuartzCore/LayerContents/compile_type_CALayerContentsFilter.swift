// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_type_CALayerContentsFilter(_ r: Recorder) {
    let _: CALayerContentsFilter.Type = CALayerContentsFilter.self
    r.record("compiled", true)
}
