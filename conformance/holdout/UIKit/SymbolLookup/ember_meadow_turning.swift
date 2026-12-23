// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_ember_meadow_turning(_ r: Recorder) {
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
        "internaldrive.fill", "drop.fill", "photo.on.rectangle.angled", "bell.and.waves.left.and.right",
        "icloud.and.arrow.down", "chevron.right", "3.circle.fill", "goforward.10",
        "chevron.compact.up", "person.crop.circle", "text.document", "ellipsis.circle.fill",
        "person.circle.fill", "chevron.forward", "document.badge.gearshape", "speaker.slash",
        "1.circle.fill", "icloud.and.arrow.up", "house.fill", "square.on.square.dashed",
        "globe.americas.fill", "bubbles.and.sparkles", "text.below.photo", "birthday.cake"]
    for name in names {
        let traits = UITraitCollection(preferredContentSizeCategory: .large)
        let c = UIImage.SymbolConfiguration(textStyle: .title1)
        r.record(name, row(UIImage(systemName: name, compatibleWith: traits)?.applyingSymbolConfiguration(c)))
    }
}
