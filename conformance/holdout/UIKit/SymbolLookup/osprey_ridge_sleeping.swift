// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_osprey_ridge_sleeping(_ r: Recorder) {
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
        "lock", "lock.shield", "key.icloud", "person.crop.circle.badge.xmark.fill",
        "hand.draw.fill", "arrowshape.turn.up.left", "arrow.up.and.line.horizontal.and.arrow.down", "cylinder.split.1x2",
        "ellipsis.bubble", "text.pad.header", "crop", "exclamationmark.circle.fill",
        "square.grid.3x3.fill", "exclamationmark.shield.fill", "backward.end.fill", "sunset"]
    for name in names {
        let view = UIImageView(image: UIImage(systemName: name))
        view.preferredSymbolConfiguration = UIImage.SymbolConfiguration(scale: .large)
        view.sizeToFit()
        r.record(name, [size(view.frame.size), size(view.intrinsicContentSize)])
    }
}
