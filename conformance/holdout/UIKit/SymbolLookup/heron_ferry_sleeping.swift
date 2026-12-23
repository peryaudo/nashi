// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_heron_ferry_sleeping(_ r: Recorder) {
    let symbol = UIImage.SymbolConfiguration(weight: .black)
    let located = symbol.withLocale(Locale(identifier: "de_DE"))
    r.record("locale", located.locale?.identifier ?? "nil")
    r.record("values", [located == symbol, located is UIImage.SymbolConfiguration, symbol.locale == nil,
                        symbol.withTraitCollection(nil) === symbol])
}
