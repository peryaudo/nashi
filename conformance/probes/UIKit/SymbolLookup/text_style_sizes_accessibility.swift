// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_text_style_sizes_accessibility(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func compact(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    let traits = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraLarge)
    let styles: [UIFont.TextStyle] = [.largeTitle, .title1, .title2, .title3, .subheadline, .body, .callout, .footnote, .caption1, .caption2]
    for style in styles {
        let font = UIFont.preferredFont(forTextStyle: style, compatibleWith: traits)
        var out: [String: Any] = ["fontPointSize": num(font.pointSize)]
        for name in ["trash", "circle"] {
            let base = UIImage(systemName: name, compatibleWith: traits)!
            out[name] = [compact(base.applyingSymbolConfiguration(UIImage.SymbolConfiguration(textStyle: style))),
                         compact(sym(name, UIImage.SymbolConfiguration(textStyle: style).applying(UIImage.Configuration(traitCollection: traits)))),
                         compact(sym(name, UIImage.SymbolConfiguration(pointSize: font.pointSize)))] as [Any]
        }
        r.record(style.rawValue, out)
    }
}
