// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_kestrel_kettle_walking(_ r: Recorder) {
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
        "line.horizontal.3.decrease.circle", "bookmark", "forward.end", "smiley",
        "clear.fill", "arrowshape.down", "wifi.slash", "doc.on.doc",
        "inset.filled.circle", "shield", "person.crop.circle.fill", "arrow.down.circle.fill",
        "highlighter", "hammer", "pin", "play.rectangle",
        "minus.square", "gift", "moon.fill", "checkmark.rectangle.fill",
        "bolt", "suitcase", "envelope.badge", "arrow.triangle.2.circlepath.icloud.fill",
        "iphone", "checkmark.rectangle", "sidebar.right", "folder.badge.gearshape",
        "square", "doc.badge.arrow.up"]
    for name in names {
        let points: [CGFloat] = [13, 16, 34]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .bold)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .small)))
        })
    }
}
