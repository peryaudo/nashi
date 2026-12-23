// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_jasper_mason_climbing(_ r: Recorder) {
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
        "wrench.adjustable.fill", "arrow.uturn.forward", "bubble.left.and.bubble.right", "lock.fill",
        "clock.arrow.trianglehead.counterclockwise.rotate.90", "checklist.checked", "strikethrough", "questionmark.circle.fill",
        "2.circle.fill", "hand.draw", "paperplane", "rectangle.portrait.and.arrow.right",
        "infinity", "person.crop.circle.badge.checkmark", "network", "xmark.circle.fill",
        "translate", "bubble.left.and.text.bubble.right", "person.crop.rectangle.stack", "text.bubble.fill",
        "number", "circle.righthalf.filled", "arrow.down.circle.dotted", "diamond",
        "arrow.up.left.and.down.right.and.arrow.up.right.and.down.left", "rectangle.stack.fill", "icloud.and.arrow.up.fill", "scanner",
        "lock.slash.fill", "camera.macro.circle"]
    for name in names {
        let points: [CGFloat] = [13, 16, 34]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .bold)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .large)))
        })
    }
}
