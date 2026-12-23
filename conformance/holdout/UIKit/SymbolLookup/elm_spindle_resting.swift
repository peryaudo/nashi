// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_elm_spindle_resting(_ r: Recorder) {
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
        "text.badge.minus", "eye.slash", "circle.lefthalf.filled", "sun.max",
        "text.bubble", "lightbulb", "ladybug.fill", "ellipsis.circle",
        "play.circle", "arrow.up.forward", "cloud.bolt", "arrow.uturn.backward.circle",
        "rectangle.stack", "chevron.up", "timer", "slash.circle",
        "list.clipboard", "sparkles", "person.3", "arrow.turn.down.left",
        "textformat", "xmark.icloud.fill", "mic", "ellipsis",
        "sun.min", "applewatch.slash", "graduationcap.fill", "text.cursor",
        "circle.grid.2x2.fill", "externaldrive.fill"]
    for name in names {
        let points: [CGFloat] = [41, 55, 73]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .regular)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .medium)))
        })
    }
}
