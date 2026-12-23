// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_nettle_meadow_resting(_ r: Recorder) {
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
        "goforward.10", "chevron.compact.up", "person.crop.circle", "text.document",
        "ellipsis.circle.fill", "person.circle.fill", "chevron.forward", "document.badge.gearshape",
        "speaker.slash", "1.circle.fill", "icloud.and.arrow.up", "house.fill",
        "square.on.square.dashed", "globe.americas.fill", "bubbles.and.sparkles", "text.below.photo",
        "birthday.cake", "doc.text.fill", "video.slash", "person.fill.checkmark",
        "poweroutlet.type.b.fill", "keyboard", "keyboard.fill", "poweroutlet.type.b"]
    for name in names {
        let weights: [UIImage.SymbolWeight] = [.semibold, .black, .light]
        r.record(name, weights.map { w -> [Any] in
            let c = UIImage.SymbolConfiguration(scale: .large)
                .applying(UIImage.SymbolConfiguration(weight: w))
                .applying(UIImage.SymbolConfiguration(pointSize: 100))
            return row(UIImage(systemName: name, withConfiguration: c))
        })
    }
}
