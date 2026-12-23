// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_amber_cellar_turning(_ r: Recorder) {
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
        "questionmark.circle", "link.badge.plus", "livephoto", "heart.fill",
        "flask", "rectangle.portrait.on.rectangle.portrait.angled.fill", "plusminus", "multiply.circle.fill",
        "checkmark.seal.fill", "multiply", "calendar", "signature",
        "bookmark.fill", "mic.fill", "cloud", "hare.fill",
        "chart.line.uptrend.xyaxis", "trash.fill", "line.3.horizontal.decrease.circle", "person.badge.key.fill",
        "hand.thumbsdown", "rectangle.grid.2x2", "gobackward.10", "livephoto.slash",
        "arrow.up.arrow.down", "video.fill", "square.and.arrow.up", "chevron.left.forwardslash.chevron.right",
        "sidebar.left", "rectangle.compress.vertical"]
    for name in names {
        let points: [CGFloat] = [11, 20, 22]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .bold)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .small)))
        })
    }
}
