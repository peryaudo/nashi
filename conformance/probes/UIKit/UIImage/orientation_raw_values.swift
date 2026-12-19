// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_orientation_raw_values(_ r: Recorder) {
    let orientations: [UIImage.Orientation] = [.up,.down,.left,.right,.upMirrored,.downMirrored,.leftMirrored,.rightMirrored]
    r.record("raw", orientations.map { $0.rawValue })
    r.record("invalid", [-1,8,100].map { UIImage.Orientation(rawValue: $0)?.rawValue ?? -999 })
}
