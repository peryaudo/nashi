// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_equality_unspecified_values(_ r: Recorder) {
    let pairs: [(String, UIImage.SymbolConfiguration, UIImage.SymbolConfiguration)] = [
        ("triple", UIImage.SymbolConfiguration(pointSize: 21), UIImage.SymbolConfiguration(pointSize: 21, weight: .unspecified, scale: .unspecified)),
        ("pair", UIImage.SymbolConfiguration(pointSize: 21), UIImage.SymbolConfiguration(pointSize: 21, weight: .unspecified)),
        ("regular", UIImage.SymbolConfiguration(weight: .regular), UIImage.SymbolConfiguration(weight: .unspecified)),
        ("regularAgainstNone", UIImage.SymbolConfiguration(weight: .regular), UIImage.SymbolConfiguration.unspecified),
        ("scaleDefault", UIImage.SymbolConfiguration(scale: .`default`), UIImage.SymbolConfiguration(scale: .unspecified)),
        ("scaleMedium", UIImage.SymbolConfiguration(scale: .`default`), UIImage.SymbolConfiguration(scale: .medium)),
        ("unspecifiedScale", UIImage.SymbolConfiguration(scale: .unspecified), UIImage.SymbolConfiguration.unspecified)]
    for (label, a, b) in pairs {
        r.record(label, [a == b, a.isEqual(to: b), a.hash == b.hash, a === b])
    }
}
