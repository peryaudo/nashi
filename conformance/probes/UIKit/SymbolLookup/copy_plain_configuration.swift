// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_copy_plain_configuration(_ r: Recorder) {
    let c = UIImage.Configuration(traitCollection: UITraitCollection(userInterfaceStyle: .dark))
    let copy = c.copy() as! UIImage.Configuration
    r.record("identical", copy === c)
    r.record("equal", copy == c)
    r.record("symbolClass", copy is UIImage.SymbolConfiguration)
    r.record("secureCoding", type(of: c).supportsSecureCoding)
}
