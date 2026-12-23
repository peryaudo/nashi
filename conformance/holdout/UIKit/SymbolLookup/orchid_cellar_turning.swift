// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_orchid_cellar_turning(_ r: Recorder) {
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
        "hand.wave", "questionmark.circle", "link.badge.plus", "livephoto",
        "heart.fill", "flask", "rectangle.portrait.on.rectangle.portrait.angled.fill", "plusminus",
        "multiply.circle.fill", "checkmark.seal.fill", "multiply", "calendar",
        "signature", "bookmark.fill", "mic.fill", "cloud",
        "hare.fill", "chart.line.uptrend.xyaxis", "trash.fill", "line.3.horizontal.decrease.circle",
        "person.badge.key.fill", "hand.thumbsdown", "rectangle.grid.2x2", "gobackward.10"]
    for name in names {
        r.record(name, [21, 32, 43, 54, 65, 76, 87, 98].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.withConfiguration(c))
        })
    }
}
