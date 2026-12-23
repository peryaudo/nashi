// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_amber_lantern_climbing(_ r: Recorder) {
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
        "wand.and.sparkles", "video", "person.3.sequence", "gear",
        "icloud", "ellipsis.curlybraces", "hourglass.bottomhalf.fill", "person.fill.and.arrow.left.and.arrow.right",
        "phone", "captions.bubble", "checkmark.square", "building.2",
        "rectangle.split.2x1", "bolt.trianglebadge.exclamationmark.fill", "rectangle.grid.3x2", "arrow.up.right.square",
        "list.bullet.rectangle.fill", "camera.circle", "person.fill", "chevron.down",
        "gauge.with.dots.needle.33percent", "questionmark.square.dashed", "archivebox.fill", "camera.macro",
        "lightbulb.max.fill", "stop.fill", "textformat.abc", "building.columns",
        "folder.badge.person.crop", "pencil"]
    for name in names {
        let points: [CGFloat] = [12, 20, 28]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .regular)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .medium)))
        })
    }
}
