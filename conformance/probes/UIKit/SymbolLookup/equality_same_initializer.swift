// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_equality_same_initializer(_ r: Recorder) {
    let pairs: [(String, UIImage.SymbolConfiguration, UIImage.SymbolConfiguration)] = [
        ("pointSize", UIImage.SymbolConfiguration(pointSize: 21), UIImage.SymbolConfiguration(pointSize: 21)),
        ("weight", UIImage.SymbolConfiguration(weight: .bold), UIImage.SymbolConfiguration(weight: .bold)),
        ("scale", UIImage.SymbolConfiguration(scale: .large), UIImage.SymbolConfiguration(scale: .large)),
        ("textStyle", UIImage.SymbolConfiguration(textStyle: .title1), UIImage.SymbolConfiguration(textStyle: .title1)),
        ("different", UIImage.SymbolConfiguration(pointSize: 21), UIImage.SymbolConfiguration(pointSize: 22))]
    for (label, a, b) in pairs {
        r.record(label, [a == b, a.isEqual(to: b), a.hash == b.hash, a === b])
    }
}
