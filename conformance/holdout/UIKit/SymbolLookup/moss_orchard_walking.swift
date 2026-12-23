// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_moss_orchard_walking(_ r: Recorder) {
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
        "doc.text.fill", "video.slash", "person.fill.checkmark", "poweroutlet.type.b.fill",
        "keyboard", "keyboard.fill", "poweroutlet.type.b", "qrcode.viewfinder",
        "character.book.closed", "globe", "list.dash.header.rectangle", "c.circle",
        "doc.viewfinder", "doc.badge.plus", "faxmachine", "3.circle",
        "shield.slash", "info.circle", "flag", "stop.circle",
        "arrow.up.arrow.down.circle", "arrow.clockwise", "eye", "cloud.sun"]
    for name in names {
        let traits = UITraitCollection(preferredContentSizeCategory: .large)
        let c = UIImage.SymbolConfiguration(textStyle: .footnote)
        r.record(name, row(UIImage(systemName: name, compatibleWith: traits)?.applyingSymbolConfiguration(c)))
    }
}
