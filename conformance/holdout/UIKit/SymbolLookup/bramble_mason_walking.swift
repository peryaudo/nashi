// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_bramble_mason_walking(_ r: Recorder) {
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
        "line.3.horizontal.decrease", "checkmark.circle", "info.circle.fill", "document.on.document",
        "arrowshape.turn.up.left.circle.fill", "square.grid.2x2.fill", "folder", "circle.hexagongrid",
        "doc.text.magnifyingglass", "sun.max.fill", "arrow.triangle.2.circlepath", "square.stack.3d.up",
        "repeat.1", "questionmark.app", "envelope.circle", "wifi.exclamationmark",
        "internaldrive", "mappin.and.ellipse", "bell.badge.fill", "icloud.slash.fill",
        "checkmark.diamond", "rectangle.grid.1x2", "envelope.circle.fill", "play.rectangle.fill"]
    for name in names {
        let weights: [UIImage.SymbolWeight] = [.black, .light, .semibold]
        r.record(name, weights.map { w -> [Any] in
            let c = UIImage.SymbolConfiguration(scale: .medium)
                .applying(UIImage.SymbolConfiguration(weight: w))
                .applying(UIImage.SymbolConfiguration(pointSize: 17))
            return row(UIImage(systemName: name, withConfiguration: c))
        })
    }
}
