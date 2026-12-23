// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_elm_cellar_turning(_ r: Recorder) {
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
        "doc.richtext", "repeat.1.circle.fill", "pause.circle.fill", "qrcode",
        "shuffle", "mail.stack", "bookmark.slash", "xmark.circle",
        "doc.zipper", "waveform", "sparkle.magnifyingglass", "arrow.left",
        "pause", "chevron.left", "square.text.square.fill", "code.on.square",
        "hand.tap.fill", "testtube.2", "plus.square", "faceid",
        "arrow.down", "bell.badge", "list.bullet", "paperplane.fill"]
    for name in names {
        r.record(name, [20, 31, 42, 53, 64, 75, 86, 97].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.applyingSymbolConfiguration(c))
        })
    }
}
