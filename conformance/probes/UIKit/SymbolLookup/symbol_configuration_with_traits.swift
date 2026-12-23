// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_symbol_configuration_with_traits(_ r: Recorder) {
    let c = UIImage.SymbolConfiguration(pointSize: 23)
    let dark = c.withTraitCollection(UITraitCollection(userInterfaceStyle: .dark))
    r.record("symbolClass", dark is UIImage.SymbolConfiguration)
    r.record("style", dark.traitCollection?.userInterfaceStyle.rawValue ?? -9)
    r.record("equal", dark == c)
    r.record("isEqual", dark.isEqual(to: c))
    r.record("receiverTraitsNil", c.traitCollection == nil)
    r.record("nilTraits", c.withTraitCollection(nil) == c)
    r.record("nilTraitsIdentical", c.withTraitCollection(nil) === c)
}
