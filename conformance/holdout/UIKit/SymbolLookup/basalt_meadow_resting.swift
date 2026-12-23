// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_basalt_meadow_resting(_ r: Recorder) {
    r.record("scale", [UIImage.SymbolScale.`default`.rawValue, UIImage.SymbolScale.unspecified.rawValue, UIImage.SymbolScale.large.rawValue])
    r.record("kept", [UIImage.SymbolScale(rawValue: 42)?.rawValue ?? -999, UIImage.SymbolWeight(rawValue: -7)?.rawValue ?? -999])
    let weights: [UIImage.SymbolWeight] = [.heavy, .thin, .semibold]
    r.record("fontWeights", weights.map { Double(($0.fontWeight().rawValue * 1000000).rounded() / 1000000) })
}
