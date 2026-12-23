// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_plain_configuration_locale(_ r: Recorder) {
    let c = UIImage.Configuration(locale: Locale(identifier: "ja_JP"))
    r.record("locale", c.locale?.identifier ?? "nil")
    r.record("traitsNil", c.traitCollection == nil)
    r.record("symbolClass", c is UIImage.SymbolConfiguration)
    r.record("nilLocale", UIImage.Configuration(locale: nil).locale?.identifier ?? "nil")
    let t = UIImage.Configuration(traitCollection: nil)
    r.record("nilTraits", t.traitCollection == nil)
}
