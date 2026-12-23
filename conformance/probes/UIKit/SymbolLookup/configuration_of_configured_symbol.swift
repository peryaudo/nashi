// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_configuration_of_configured_symbol(_ r: Recorder) {
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    let given = UIImage.SymbolConfiguration(pointSize: 28, weight: .bold, scale: .large)
    let i = sym("circle", given)!
    r.record("equalsGiven", i.symbolConfiguration == given)
    r.record("isEqualGiven", i.symbolConfiguration?.isEqual(to: given) ?? false)
    r.record("identicalGiven", i.symbolConfiguration === given)
    r.record("configurationEqualsGiven", i.configuration == given)
    r.record("traitsNil", i.symbolConfiguration?.traitCollection == nil)
}
