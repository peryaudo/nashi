// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_kelp_ridge_walking(_ r: Recorder) {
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
        "arrowshape.down.circle", "arrow.down.to.line", "bubble.right", "person.2.fill",
        "textformat.size", "link.circle.fill", "crown", "square.and.pencil",
        "square.grid.3x3", "person.crop.circle.badge.xmark", "envelope.open", "speaker.wave.3",
        "arrow.up.circle", "play.tv", "externaldrive", "character.bubble",
        "clock.fill", "pencil.and.list.clipboard", "arrowtriangle.up.fill", "wand.and.sparkles",
        "video", "person.3.sequence", "gear", "icloud"]
    for name in names {
        r.record(name, [14, 25, 36, 47, 58, 69, 80, 91].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.applyingSymbolConfiguration(c))
        })
    }
}
