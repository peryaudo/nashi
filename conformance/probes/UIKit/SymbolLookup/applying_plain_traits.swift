// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_applying_plain_traits(_ r: Recorder) {
    let c = UIImage.SymbolConfiguration(pointSize: 23)
    let plain = UIImage.Configuration(traitCollection: UITraitCollection(userInterfaceStyle: .dark))
    let result = c.applying(plain)
    r.record("symbolClass", result is UIImage.SymbolConfiguration)
    r.record("equalsReceiver", result == c)
    r.record("style", result.traitCollection?.userInterfaceStyle.rawValue ?? -9)
    let other = plain.applying(c)
    r.record("reversedSymbolClass", other is UIImage.SymbolConfiguration)
    r.record("reversedStyle", other.traitCollection?.userInterfaceStyle.rawValue ?? -9)
}
