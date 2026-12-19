// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_autumn_elm_leaf(_ r: Recorder) {
    let values = ["", "other-gravity"]
    r.record("stored", values.map { CALayerContentsGravity(rawValue: $0).rawValue })
}
