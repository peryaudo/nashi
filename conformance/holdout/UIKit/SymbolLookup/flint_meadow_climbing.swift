// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_flint_meadow_climbing(_ r: Recorder) {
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
        "wallet.pass", "person.slash", "arrow.uturn.down.circle", "1.circle",
        "goforward", "exclamationmark.triangle.fill", "arrow.down.circle", "line.horizontal.3.decrease.circle",
        "bookmark", "forward.end", "smiley", "clear.fill",
        "arrowshape.down", "wifi.slash", "doc.on.doc", "inset.filled.circle",
        "shield", "person.crop.circle.fill", "arrow.down.circle.fill", "highlighter",
        "hammer", "pin", "play.rectangle", "minus.square"]
    for name in names {
        r.record(name, [17, 28, 39, 50, 61, 72, 83, 94].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.withConfiguration(c))
        })
    }
}
