// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_CALayerContentsFilter_linear(_ r: Recorder) {
    let _: () -> CALayerContentsFilter = { CALayerContentsFilter.linear }
    r.record("compiled", true)
}
