// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_text_style_scales(_ r: Recorder) {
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
    let styles: [UIFont.TextStyle] = [.body, .largeTitle, .caption2]
    let scales: [UIImage.SymbolScale] = [.`default`, .small, .medium, .large]
    for style in styles {
        var out: [String: Any] = [:]
        for s in scales {
            out[String(s.rawValue)] = compact(sym("square.and.arrow.up", UIImage.SymbolConfiguration(textStyle: style, scale: s)))
        }
        r.record(style.rawValue, out)
    }
}
