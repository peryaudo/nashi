// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_applying_automatic_color_rendering_mode(_ r: Recorder) {
    let other = UIImage.SymbolConfiguration(colorRenderingMode: .gradient)
    let automatic = UIImage.SymbolConfiguration(colorRenderingMode: .automatic)
    let result = other.applying(automatic)
    r.record("equalsOther", result == other)
    r.record("equalsAutomatic", result == automatic)
}
