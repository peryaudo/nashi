// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_spring_robin_chirp(_ r: Recorder) {
    let values = ["", "other-filter"]
    r.record("stored", values.map { CALayerContentsFilter(rawValue: $0).rawValue })
}
