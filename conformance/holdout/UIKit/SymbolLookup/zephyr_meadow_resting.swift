// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_zephyr_meadow_resting(_ r: Recorder) {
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
        "camera.macro.circle", "text.badge.minus", "eye.slash", "circle.lefthalf.filled",
        "sun.max", "text.bubble", "lightbulb", "ladybug.fill",
        "ellipsis.circle", "play.circle", "arrow.up.forward", "cloud.bolt",
        "arrow.uturn.backward.circle", "rectangle.stack", "chevron.up", "timer",
        "slash.circle", "list.clipboard", "sparkles", "person.3",
        "arrow.turn.down.left", "textformat", "xmark.icloud.fill", "mic"]
    for name in names {
        r.record(name, [11, 22, 33, 44, 55, 66, 77, 88, 99].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.withConfiguration(c))
        })
    }
}
