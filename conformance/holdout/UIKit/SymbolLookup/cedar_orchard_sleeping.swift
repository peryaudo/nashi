// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_cedar_orchard_sleeping(_ r: Recorder) {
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
        "arrow.up.right", "delete.left.fill", "wrench.and.screwdriver.fill", "gearshape.2",
        "building.2.crop.circle", "list.bullet.rectangle.portrait", "square.stack.fill", "note.text",
        "network.badge.shield.half.filled", "square.and.arrow.up.circle.fill", "folder.badge.minus", "minus.circle.fill",
        "person.badge.key", "textformat.subscript", "globe.americas", "plus.message.fill",
        "forward.fill", "square.and.arrow.up.fill", "square.and.arrow.down", "quote.bubble",
        "exclamationmark.bubble.fill", "plus", "rectangle.portrait.and.arrow.forward", "person.crop.rectangle.stack.fill"]
    for name in names {
        r.record(name, [8, 19, 30, 41, 52, 63, 74, 85, 96].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.applyingSymbolConfiguration(c))
        })
    }
}
