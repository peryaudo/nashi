// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_jasper_lantern_resting(_ r: Recorder) {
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
        "hand.tap", "arrow.up.right.circle", "photo.on.rectangle.angled.fill", "switch.2",
        "photo", "doc.richtext", "repeat.1.circle.fill", "pause.circle.fill",
        "qrcode", "shuffle", "mail.stack", "bookmark.slash",
        "xmark.circle", "doc.zipper", "waveform", "sparkle.magnifyingglass",
        "arrow.left", "pause", "chevron.left", "square.text.square.fill",
        "code.on.square", "hand.tap.fill", "testtube.2", "plus.square",
        "faceid", "arrow.down", "bell.badge", "list.bullet",
        "paperplane.fill", "hand.wave"]
    for name in names {
        let points: [CGFloat] = [15, 28, 34]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .semibold)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .large)))
        })
    }
}
