// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_nettle_meadow_walking(_ r: Recorder) {
    let source = UIImage.SymbolConfiguration(pointSize: 34, weight: .semibold, scale: .small)
    r.record("point", [source.configurationWithoutPointSizeAndWeight() == UIImage.SymbolConfiguration(scale: .small),
                       source.configurationWithoutScale() == UIImage.SymbolConfiguration(pointSize: 34, weight: .semibold),
                       source.configurationWithoutWeight() == UIImage.SymbolConfiguration(pointSize: 34, weight: .unspecified, scale: .small),
                       source.configurationWithoutTextStyle() === source])
}
