// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_kestrel_ridge_turning(_ r: Recorder) {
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
        "pause.fill", "speaker", "chevron.up.circle", "minus.square.fill",
        "globe.europe.africa", "key", "gobackward", "slowmo",
        "arrow.up.forward.square", "triangle.fill", "arrow.left.arrow.right", "line.3.horizontal",
        "exclamationmark.circle", "photo.fill", "arrow.uturn.backward", "rectangle.stack.badge.person.crop.fill",
        "quote.bubble.fill", "text.magnifyingglass", "figure.climbing", "film",
        "xmark", "battery.100", "mountain.2.fill", "calendar.badge.clock"]
    for name in names {
        let weights: [UIImage.SymbolWeight] = [.heavy, .thin, .medium]
        r.record(name, weights.map { w -> [Any] in
            let c = UIImage.SymbolConfiguration(scale: .small)
                .applying(UIImage.SymbolConfiguration(weight: w))
                .applying(UIImage.SymbolConfiguration(pointSize: 100))
            return row(UIImage(systemName: name, withConfiguration: c))
        })
    }
}
