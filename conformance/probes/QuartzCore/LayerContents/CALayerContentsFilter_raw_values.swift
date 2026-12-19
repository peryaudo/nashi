// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_CALayerContentsFilter_raw_values(_ r: Recorder) {
    let values: [CALayerContentsFilter] = [.linear, .nearest, .trilinear]
    r.record("strings", values.map { $0.rawValue })
}
