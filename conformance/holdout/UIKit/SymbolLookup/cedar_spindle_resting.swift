// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_cedar_spindle_resting(_ r: Recorder) {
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
        "plus.bubble", "text.badge.checkmark", "server.rack", "paintpalette.fill",
        "arrowshape.up.circle", "badge.plus.radiowaves.right", "scroll", "person.text.rectangle",
        "flame", "pip.enter", "arrow.trianglehead.clockwise", "rectangle.grid.2x2.fill",
        "hand.raised.slash", "doc", "clock.arrow.circlepath", "arrow.uturn.down",
        "books.vertical.fill", "arrowshape.turn.up.left.fill", "square.and.arrow.down.fill", "hand.tap",
        "arrow.up.right.circle", "photo.on.rectangle.angled.fill", "switch.2", "photo"]
    for name in names {
        r.record(name, [19, 30, 41, 52, 63, 74, 85, 96].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.withConfiguration(c))
        })
    }
}
