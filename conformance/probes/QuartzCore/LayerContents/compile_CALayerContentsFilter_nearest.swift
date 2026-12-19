// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_CALayerContentsFilter_nearest(_ r: Recorder) {
    let _: () -> CALayerContentsFilter = { CALayerContentsFilter.nearest }
    r.record("compiled", true)
}
