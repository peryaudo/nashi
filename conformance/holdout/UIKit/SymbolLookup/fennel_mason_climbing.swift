// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_fennel_mason_climbing(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func size(_ s: CGSize) -> [Any] { [num(s.width), num(s.height)] }
    func row(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    let names: [String] = [
        "wifi.exclamationmark.circle", "forward.end.fill", "arrow.triangle.2.circlepath.icloud", "at",
        "doc.on.doc.fill", "xmark.bin", "arrow.uturn.right", "pause.fill",
        "speaker", "chevron.up.circle", "minus.square.fill", "globe.europe.africa",
        "key", "gobackward", "slowmo", "arrow.up.forward.square",
        "triangle.fill", "arrow.left.arrow.right", "line.3.horizontal", "exclamationmark.circle",
        "photo.fill", "arrow.uturn.backward", "rectangle.stack.badge.person.crop.fill", "quote.bubble.fill"]
    for name in names {
        let traits = UITraitCollection(preferredContentSizeCategory: .large)
        let c = UIImage.SymbolConfiguration(textStyle: .headline)
        r.record(name, row(UIImage(systemName: name, compatibleWith: traits)?.applyingSymbolConfiguration(c)))
    }
}
