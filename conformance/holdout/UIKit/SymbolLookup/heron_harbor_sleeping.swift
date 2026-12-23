// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_heron_harbor_sleeping(_ r: Recorder) {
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
        "checklist.checked", "strikethrough", "questionmark.circle.fill", "2.circle.fill",
        "hand.draw", "paperplane", "rectangle.portrait.and.arrow.right", "infinity",
        "person.crop.circle.badge.checkmark", "network", "xmark.circle.fill", "translate",
        "bubble.left.and.text.bubble.right", "person.crop.rectangle.stack", "text.bubble.fill", "number",
        "circle.righthalf.filled", "arrow.down.circle.dotted", "diamond", "arrow.up.left.and.down.right.and.arrow.up.right.and.down.left",
        "rectangle.stack.fill", "icloud.and.arrow.up.fill", "scanner", "lock.slash.fill"]
    for name in names {
        r.record(name, [10, 21, 32, 43, 54, 65, 76, 87, 98].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.applyingSymbolConfiguration(c))
        })
    }
}
