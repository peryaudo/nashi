// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_gorse_kettle_resting(_ r: Recorder) {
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
        "flask.fill", "arrow.up.document", "star.circle", "plus.circle",
        "book.pages", "doc.text", "moon.zzz.fill", "exclamationmark.icloud.fill",
        "backward.end", "quote.opening", "checkmark", "list.bullet.rectangle",
        "arrow.down.and.line.horizontal.and.arrow.up", "applewatch.radiowaves.left.and.right", "bell.fill", "waveform.path",
        "hand.raised", "list.bullet.indent", "square.on.square", "minus.circle",
        "heart", "circle.slash", "play.fill", "safari",
        "applewatch", "arrow.down.right", "chart.bar", "person.3.fill",
        "doc.text.viewfinder", "music.note"]
    for name in names {
        let points: [CGFloat] = [15, 28, 34]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .semibold)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .medium)))
        })
    }
}
