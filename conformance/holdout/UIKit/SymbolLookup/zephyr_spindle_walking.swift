// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_zephyr_spindle_walking(_ r: Recorder) {
    let c = UIImage.SymbolConfiguration(textStyle: .title2)
    let image = UIImage(systemName: "camera", withConfiguration: c)!
    let tinted = image.withTintColor(.blue, renderingMode: .alwaysOriginal)
    r.record("values", [tinted.isSymbolImage, tinted.symbolConfiguration == c, tinted == image])
    r.record("mode", tinted.renderingMode.rawValue)
}
