// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_alder_orchard_sleeping(_ r: Recorder) {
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
        "mail", "photo.badge.exclamationmark", "checkmark.circle.fill", "chevron.right.2",
        "arrow.right", "person.2.circle", "person.2.slash", "list.bullet.below.rectangle",
        "person.badge.minus", "banknote.fill", "xmark.icloud", "trash",
        "key.fill", "photo.badge.exclamationmark.fill", "icloud.fill", "chevron.backward.circle",
        "bell", "speaker.slash.fill", "calendar.badge.plus", "lock.rotation",
        "arrowshape.turn.up.left.circle", "icloud.slash", "square.and.line.vertical.and.square.fill", "terminal"]
    for name in names {
        let weights: [UIImage.SymbolWeight] = [.thin, .medium, .heavy]
        r.record(name, weights.map { w -> [Any] in
            let c = UIImage.SymbolConfiguration(scale: .large)
                .applying(UIImage.SymbolConfiguration(weight: w))
                .applying(UIImage.SymbolConfiguration(pointSize: 17))
            return row(UIImage(systemName: name, withConfiguration: c))
        })
    }
}
