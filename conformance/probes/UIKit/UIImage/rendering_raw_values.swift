// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_rendering_raw_values(_ r: Recorder) {
    let modes: [UIImage.RenderingMode] = [.automatic,.alwaysOriginal,.alwaysTemplate]
    r.record("raw", modes.map { $0.rawValue })
    r.record("invalid", [-1,3,100].map { UIImage.RenderingMode(rawValue: $0)?.rawValue ?? -999 })
}
