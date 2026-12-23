// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_russet_mason_walking(_ r: Recorder) {
    let c = UIImage.SymbolConfiguration(paletteColors: [.yellow, .gray])
    let image = UIImage(systemName: "bookmark", withConfiguration: c)!
    r.record("values", [image == UIImage(systemName: "bookmark"), image.symbolConfiguration == c, c == .unspecified])
    r.record("mode", image.renderingMode.rawValue)
}
