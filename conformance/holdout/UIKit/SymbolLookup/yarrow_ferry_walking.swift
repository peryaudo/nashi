// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_yarrow_ferry_walking(_ r: Recorder) {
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
        "key.horizontal", "party.popper", "flag.fill", "plus.circle.fill",
        "arrowtriangle.down.fill", "doc.plaintext", "hand.point.up.left.fill", "paperclip",
        "antenna.radiowaves.left.and.right.slash", "hand.point.up.braille.fill", "hourglass.tophalf.fill", "arrowshape.down.circle",
        "arrow.down.to.line", "bubble.right", "person.2.fill", "textformat.size",
        "link.circle.fill", "crown", "square.and.pencil", "square.grid.3x3",
        "person.crop.circle.badge.xmark", "envelope.open", "speaker.wave.3", "arrow.up.circle",
        "play.tv", "externaldrive", "character.bubble", "clock.fill",
        "pencil.and.list.clipboard", "arrowtriangle.up.fill"]
    for name in names {
        let points: [CGFloat] = [11, 20, 22]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .bold)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .large)))
        })
    }
}
