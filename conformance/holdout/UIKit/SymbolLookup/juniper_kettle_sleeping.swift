// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_juniper_kettle_sleeping(_ r: Recorder) {
    let source = UIImage.SymbolConfiguration(textStyle: .footnote)
    r.record("style", [source.configurationWithoutTextStyle() == .unspecified, source.configurationWithoutScale() === source,
                       source.configurationWithoutWeight() == source, source.configurationWithoutPointSizeAndWeight() == source])
}
