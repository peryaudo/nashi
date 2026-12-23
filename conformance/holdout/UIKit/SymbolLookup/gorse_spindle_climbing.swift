// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_gorse_spindle_climbing(_ r: Recorder) {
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
        "line.horizontal.3.decrease.circle.fill", "delete.left", "doc.plaintext.fill", "text.page.fill",
        "bubble.left", "arrow.forward", "chevron.up.chevron.down", "person.fill.badge.plus",
        "line.3.horizontal.decrease.circle.fill", "doc.badge.gearshape", "chart.bar.yaxis", "doc.on.clipboard",
        "arrow.left.arrow.right.circle", "hand.wave.fill", "person.fill.viewfinder", "gearshape",
        "circle.fill", "clock.badge", "arrow.up.to.line", "pencil.and.scribble",
        "speaker.wave.2", "square.stack.3d.up.fill", "square.grid.2x2", "wallet.pass",
        "person.slash", "arrow.uturn.down.circle", "1.circle", "goforward",
        "exclamationmark.triangle.fill", "arrow.down.circle"]
    for name in names {
        let points: [CGFloat] = [11, 17, 22]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .semibold)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .large)))
        })
    }
}
