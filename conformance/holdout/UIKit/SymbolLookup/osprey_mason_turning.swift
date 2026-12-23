// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_osprey_mason_turning(_ r: Recorder) {
    let c = UIImage.SymbolConfiguration(pointSize: 28)
    let image = UIImage(systemName: "star", withConfiguration: c)!
    for (label, derived) in [("template", image.withRenderingMode(.alwaysTemplate)), ("shifted", image.withBaselineOffset(fromBottom: -2))] {
        r.record(label, [derived.isSymbolImage, derived.symbolConfiguration == c, derived == image,
                         derived.size == image.size])
        r.record(label + "Baseline", derived.baselineOffsetFromBottom.map { Double(($0 * 1000000).rounded() / 1000000) as Any } ?? "nil")
    }
}
