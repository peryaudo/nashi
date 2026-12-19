// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_resizing_raw_values(_ r: Recorder) {
    r.record("raw", [UIImage.ResizingMode.tile.rawValue, UIImage.ResizingMode.stretch.rawValue])
    r.record("invalid", [-1,2,100].map { UIImage.ResizingMode(rawValue: $0)?.rawValue ?? -999 })
}
