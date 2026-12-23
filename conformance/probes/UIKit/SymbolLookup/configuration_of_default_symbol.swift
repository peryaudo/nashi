// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_configuration_of_default_symbol(_ r: Recorder) {
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    let i = sym("trash")!
    let s = i.symbolConfiguration
    r.record("present", s != nil)
    r.record("equalsUnspecified", s == UIImage.SymbolConfiguration.unspecified)
    r.record("isEqualUnspecified", s?.isEqual(to: .unspecified) ?? false)
    r.record("isEqualNil", s?.isEqual(to: nil) ?? false)
    r.record("traitsNil", s?.traitCollection == nil)
    r.record("localeNil", s?.locale == nil)
    r.record("equalsScaleMedium", s == UIImage.SymbolConfiguration(scale: .medium))
    r.record("equalsScaleDefault", s == UIImage.SymbolConfiguration(scale: .`default`))
    r.record("equalsBody", s == UIImage.SymbolConfiguration(textStyle: .body))
    let c = i.configuration
    r.record("configurationPresent", c != nil)
    r.record("configurationIsSymbol", c is UIImage.SymbolConfiguration)
    r.record("configurationEqualsSymbol", c == s)
}
