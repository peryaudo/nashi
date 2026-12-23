// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_table_point_100_21(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func row(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    let names: [String] = [
        "arrow.clockwise.icloud", "arrow.down.and.line.horizontal.and.arrow.up", "arrow.triangle.2.circlepath.icloud", "arrow.turn.down.left",
        "arrow.up.and.down.text.horizontal", "arrow.up.and.line.horizontal.and.arrow.down", "arrow.up.bin", "arrow.up.document",
        "arrow.up.forward.square", "arrow.up.left.and.down.right.and.arrow.up.right.and.down.left", "arrowshape.down", "arrowshape.turn.up.left.circle",
        "birthday.cake", "briefcase", "bubbles.and.sparkles", "building.2.crop.circle",
        "camera.circle", "camera.macro"]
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
