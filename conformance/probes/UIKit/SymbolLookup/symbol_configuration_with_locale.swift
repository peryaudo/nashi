// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_symbol_configuration_with_locale(_ r: Recorder) {
    let c = UIImage.SymbolConfiguration(pointSize: 23)
    let french = c.withLocale(Locale(identifier: "fr_FR"))
    r.record("symbolClass", french is UIImage.SymbolConfiguration)
    r.record("locale", french.locale?.identifier ?? "nil")
    r.record("equal", french == c)
    r.record("isEqual", french.isEqual(to: c))
    r.record("receiverLocale", c.locale?.identifier ?? "nil")
    r.record("cleared", french.withLocale(nil).locale?.identifier ?? "nil")
}
