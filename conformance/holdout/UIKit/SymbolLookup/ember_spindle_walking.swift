// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_ember_spindle_walking(_ r: Recorder) {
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
        "multiply.circle", "arrowtriangle.down.circle", "laptopcomputer.and.iphone", "camera",
        "arrow.up.bin", "person.2.wave.2", "app.badge.fill", "tree.fill",
        "person.crop.circle.badge.exclamationmark", "bird.fill", "shield.lefthalf.filled", "textformat.superscript",
        "hand.thumbsup", "antenna.radiowaves.left.and.right", "chevron.down.circle", "dollarsign.circle.fill",
        "photo.on.rectangle", "gearshape.2.fill", "gearshape.fill", "wrench.adjustable.fill",
        "arrow.uturn.forward", "bubble.left.and.bubble.right", "lock.fill", "clock.arrow.trianglehead.counterclockwise.rotate.90"]
    for name in names {
        r.record(name, [9, 20, 31, 42, 53, 64, 75, 86, 97].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.withConfiguration(c))
        })
    }
}
