// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_applying_automatic_variable_value_mode(_ r: Recorder) {
    let other = UIImage.SymbolConfiguration(variableValueMode: .draw)
    let automatic = UIImage.SymbolConfiguration(variableValueMode: .automatic)
    let result = other.applying(automatic)
    r.record("equalsOther", result == other)
    r.record("equalsAutomatic", result == automatic)
}
