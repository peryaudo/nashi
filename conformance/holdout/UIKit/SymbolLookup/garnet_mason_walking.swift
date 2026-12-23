// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_garnet_mason_walking(_ r: Recorder) {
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
        "record.circle", "arrow.up", "exclamationmark.bubble", "xmark.square",
        "tag", "wand.and.stars", "rectangle.on.rectangle", "apps.iphone",
        "rectangle.leftthird.inset.filled", "rectangle.expand.vertical", "book.closed", "exclamationmark.triangle",
        "shield.checkerboard", "sun.min.fill", "person.crop.circle.badge.plus", "checklist.unchecked",
        "star.fill", "rectangle.stack.badge.minus", "tray.and.arrow.up", "plusminus.circle.fill",
        "list.clipboard.fill", "circlebadge.fill", "checkmark.icloud.fill", "rectangle.and.pencil.and.ellipsis",
        "questionmark", "play.circle.fill", "pin.fill", "arrow.clockwise.icloud",
        "checkmark.square.fill", "photo.badge.plus"]
    for name in names {
        let styles: [UIFont.TextStyle] = [.callout, .title3, .headline]
        r.record(name, styles.map {
            row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(textStyle: $0, scale: .small)))
        })
    }
}
