// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_enum_mode_values(_ r: Recorder) {
    let colors: [UIImage.SymbolColorRenderingMode] = [.automatic, .flat, .gradient]
    let values: [UIImage.SymbolVariableValueMode] = [.automatic, .color, .draw]
    r.record("colorRaw", colors.map { $0.rawValue })
    r.record("variableRaw", values.map { $0.rawValue })
    for raw in [-1, 0, 3, 99] {
        r.record("color\(raw)", UIImage.SymbolColorRenderingMode(rawValue: raw)?.rawValue ?? -999)
        r.record("variable\(raw)", UIImage.SymbolVariableValueMode(rawValue: raw)?.rawValue ?? -999)
    }
}
