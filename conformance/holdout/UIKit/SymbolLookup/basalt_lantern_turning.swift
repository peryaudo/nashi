// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_basalt_lantern_turning(_ r: Recorder) {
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
        "ellipsis", "sun.min", "applewatch.slash", "graduationcap.fill",
        "text.cursor", "circle.grid.2x2.fill", "externaldrive.fill", "flask.fill",
        "arrow.up.document", "star.circle", "plus.circle", "book.pages",
        "doc.text", "moon.zzz.fill", "exclamationmark.icloud.fill", "backward.end",
        "quote.opening", "checkmark", "list.bullet.rectangle", "arrow.down.and.line.horizontal.and.arrow.up",
        "applewatch.radiowaves.left.and.right", "bell.fill", "waveform.path", "hand.raised"]
    for name in names {
        r.record(name, [12, 23, 34, 45, 56, 67, 78, 89, 100].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.applyingSymbolConfiguration(c))
        })
    }
}
