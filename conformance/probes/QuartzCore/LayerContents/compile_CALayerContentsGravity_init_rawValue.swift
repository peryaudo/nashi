// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_LayerContents_compile_CALayerContentsGravity_init_rawValue(_ r: Recorder) {
    let _: (String) -> CALayerContentsGravity = { CALayerContentsGravity(rawValue: $0) }
    r.record("compiled", true)
}
