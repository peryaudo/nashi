// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_russet_cellar_walking(_ r: Recorder) {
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
        "list.bullet.indent", "square.on.square", "minus.circle", "heart",
        "circle.slash", "play.fill", "safari", "applewatch",
        "arrow.down.right", "chart.bar", "person.3.fill", "doc.text.viewfinder",
        "music.note", "key.horizontal", "party.popper", "flag.fill",
        "plus.circle.fill", "arrowtriangle.down.fill", "doc.plaintext", "hand.point.up.left.fill",
        "paperclip", "antenna.radiowaves.left.and.right.slash", "hand.point.up.braille.fill", "hourglass.tophalf.fill"]
    for name in names {
        r.record(name, [13, 24, 35, 46, 57, 68, 79, 90].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.withConfiguration(c))
        })
    }
}
