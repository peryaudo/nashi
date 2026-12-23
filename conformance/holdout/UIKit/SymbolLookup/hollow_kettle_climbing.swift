// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_hollow_kettle_climbing(_ r: Recorder) {
    let image = UIImage(systemName: "bell")!
    let c = image.symbolConfiguration
    r.record("values", [c != nil, c == .unspecified, c?.traitCollection == nil, c == UIImage.SymbolConfiguration(weight: .regular),
                        image.configuration is UIImage.SymbolConfiguration, image.configuration == c])
}
