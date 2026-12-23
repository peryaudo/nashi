// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_cobalt_meadow_climbing(_ r: Recorder) {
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
        "moon", "exclamationmark.octagon", "bubble.left.fill", "scope",
        "figure.2.circle", "house", "clock.arrow.2.circlepath", "arrow.backward",
        "plus.square.fill", "gearshape.arrow.triangle.2.circlepath", "wallet.fill", "plus.bubble",
        "text.badge.checkmark", "server.rack", "paintpalette.fill", "arrowshape.up.circle",
        "badge.plus.radiowaves.right", "scroll", "person.text.rectangle", "flame",
        "pip.enter", "arrow.trianglehead.clockwise", "rectangle.grid.2x2.fill", "hand.raised.slash",
        "doc", "clock.arrow.circlepath", "arrow.uturn.down", "books.vertical.fill",
        "arrowshape.turn.up.left.fill", "square.and.arrow.down.fill"]
    for name in names {
        let points: [CGFloat] = [41, 55, 73]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .regular)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .medium)))
        })
    }
}
