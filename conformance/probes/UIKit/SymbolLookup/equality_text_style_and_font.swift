// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_equality_text_style_and_font(_ r: Recorder) {
    let pairs: [(String, UIImage.SymbolConfiguration, UIImage.SymbolConfiguration)] = [
        ("bodyPoint", UIImage.SymbolConfiguration(textStyle: .body), UIImage.SymbolConfiguration(pointSize: 17)),
        ("bodyFont", UIImage.SymbolConfiguration(textStyle: .body), UIImage.SymbolConfiguration(font: UIFont.preferredFont(forTextStyle: .body, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)))),
        ("fontPoint", UIImage.SymbolConfiguration(font: UIFont.systemFont(ofSize: 19)), UIImage.SymbolConfiguration(pointSize: 19)),
        ("textStyleScale", UIImage.SymbolConfiguration(textStyle: .body), UIImage.SymbolConfiguration(textStyle: .body, scale: .unspecified))]
    for (label, a, b) in pairs {
        r.record(label, [a == b, a.isEqual(to: b), a.hash == b.hash, a === b])
    }
}
