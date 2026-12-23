// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_willow_ferry_turning(_ r: Recorder) {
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
        "photo.badge.exclamationmark", "checkmark.circle.fill", "chevron.right.2", "arrow.right",
        "person.2.circle", "person.2.slash", "list.bullet.below.rectangle", "person.badge.minus",
        "banknote.fill", "xmark.icloud", "trash", "key.fill",
        "photo.badge.exclamationmark.fill", "icloud.fill", "chevron.backward.circle", "bell",
        "speaker.slash.fill", "calendar.badge.plus", "lock.rotation", "arrowshape.turn.up.left.circle",
        "icloud.slash", "square.and.line.vertical.and.square.fill", "terminal", "xmark.shield",
        "arrow.2.squarepath", "book", "bold", "arrow.2.circlepath.circle",
        "text.alignleft", "arrow.down.doc"]
    for name in names {
        let styles: [UIFont.TextStyle] = [.callout, .title3, .headline]
        r.record(name, styles.map {
            row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(textStyle: $0, scale: .medium)))
        })
    }
}
