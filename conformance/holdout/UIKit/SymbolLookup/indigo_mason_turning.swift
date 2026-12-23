// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_indigo_mason_turning(_ r: Recorder) {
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
        "gift", "moon.fill", "checkmark.rectangle.fill", "bolt",
        "suitcase", "envelope.badge", "arrow.triangle.2.circlepath.icloud.fill", "iphone",
        "checkmark.rectangle", "sidebar.right", "folder.badge.gearshape", "square",
        "doc.badge.arrow.up", "moon", "exclamationmark.octagon", "bubble.left.fill",
        "scope", "figure.2.circle", "house", "clock.arrow.2.circlepath",
        "arrow.backward", "plus.square.fill", "gearshape.arrow.triangle.2.circlepath", "wallet.fill"]
    for name in names {
        r.record(name, [18, 29, 40, 51, 62, 73, 84, 95].map { p -> [Any] in
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            return row(UIImage(systemName: name)?.applyingSymbolConfiguration(c))
        })
    }
}
