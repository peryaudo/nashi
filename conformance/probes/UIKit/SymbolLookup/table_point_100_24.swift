// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_table_point_100_24(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func row(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    let names: [String] = [
        "plus.square", "point.3.filled.connected.trianglepath.dotted", "rectangle.and.pencil.and.ellipsis", "rectangle.and.text.magnifyingglass",
        "rectangle.grid.1x2", "rectangle.leftthird.inset.filled", "scanner", "shield.checkered",
        "shield.lefthalf.filled", "shield.slash", "slash.circle", "stop.circle",
        "strikethrough", "switch.2", "terminal", "text.append",
        "text.below.photo", "text.book.closed"]
    let weights: [UIImage.SymbolWeight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    let scales: [UIImage.SymbolScale] = [.small, .medium, .large]
    for name in names {
        var rows: [[Any]] = []
        for w in weights {
            for s in scales {
                let c = UIImage.SymbolConfiguration(pointSize: 100, weight: w, scale: s)
                rows.append(row(UIImage(systemName: name, withConfiguration: c)))
            }
        }
        r.record(name, rows)
    }
}
