// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_equality_nil_argument(_ r: Recorder) {
    r.record("unspecified", UIImage.SymbolConfiguration.unspecified.isEqual(to: nil))
    r.record("pointSize", UIImage.SymbolConfiguration(pointSize: 12).isEqual(to: nil))
    r.record("monochrome", UIImage.SymbolConfiguration.preferringMonochrome().isEqual(to: nil))
    r.record("unspecifiedTwice", UIImage.SymbolConfiguration.unspecified === UIImage.SymbolConfiguration.unspecified)
}
