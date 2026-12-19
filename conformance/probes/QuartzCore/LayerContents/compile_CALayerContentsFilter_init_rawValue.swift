// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_CALayerContentsFilter_init_rawValue(_ r: Recorder) {
    let _: (String) -> CALayerContentsFilter = { CALayerContentsFilter(rawValue: $0) }
    r.record("compiled", true)
}
