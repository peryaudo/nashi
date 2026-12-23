// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_table_point_100_32(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func row(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    let names: [String] = [
        "square.stack.fill", "stop.fill", "sun.min.fill", "tray.fill",
        "triangle.fill", "wrench.adjustable.fill", "wrench.and.screwdriver.fill", "xmark.bin.fill",
        "battery.100percent", "cellularbars", "house.fill", "internaldrive.fill",
        "circle.grid.2x2.fill", "doc.on.doc.fill", "rectangle.portrait.on.rectangle.portrait.angled.fill", "archivebox.fill",
        "arrow.down.circle.fill", "arrow.triangle.2.circlepath.icloud.fill"]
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
