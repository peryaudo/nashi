// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_yarrow_ferry_resting(_ r: Recorder) {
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
        "chevron.compact.up", "person.crop.circle", "text.document", "ellipsis.circle.fill",
        "person.circle.fill", "chevron.forward", "document.badge.gearshape", "speaker.slash",
        "1.circle.fill", "icloud.and.arrow.up", "house.fill", "square.on.square.dashed",
        "globe.americas.fill", "bubbles.and.sparkles", "text.below.photo", "birthday.cake",
        "doc.text.fill", "video.slash", "person.fill.checkmark", "poweroutlet.type.b.fill",
        "keyboard", "keyboard.fill", "poweroutlet.type.b", "qrcode.viewfinder",
        "character.book.closed", "globe", "list.dash.header.rectangle", "c.circle",
        "doc.viewfinder", "doc.badge.plus"]
    for name in names {
        let styles: [UIFont.TextStyle] = [.callout, .title3, .headline]
        r.record(name, styles.map {
            row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(textStyle: $0, scale: .large)))
        })
    }
}
