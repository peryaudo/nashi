// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_CALayerContentsGravity_unknown(_ r: Recorder) {
    let values = ["", "custom-value"]
    r.record("stored", values.map { CALayerContentsGravity(rawValue: $0).rawValue })
}
