// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_CALayerContentsFilter_roundtrip(_ r: Recorder) {
    let values: [CALayerContentsFilter] = [.linear, .nearest, .trilinear]
    r.record("equal", values.map { CALayerContentsFilter(rawValue: $0.rawValue) == $0 })
    r.record("unique", Set(values).count)
}
