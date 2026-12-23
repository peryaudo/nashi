// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_lichen_spindle_turning(_ r: Recorder) {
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
        "xmark.octagon.fill", "chevron.backward", "tray.full", "laptopcomputer.and.arrow.down",
        "checkmark.shield", "network.slash", "rectangle", "person",
        "person.badge.plus", "trash.circle", "pin.slash", "bird",
        "newspaper", "dot.radiowaves.right", "checkmark.seal", "2.circle",
        "arrow.turn.down.right", "bolt.fill", "folder.fill", "filemenu.and.selection",
        "battery.100percent", "cube", "square.stack", "hand.raised.fill",
        "point.3.filled.connected.trianglepath.dotted", "leaf", "storefront", "figure.wave",
        "circle", "shield.checkered"]
    for name in names {
        let styles: [UIFont.TextStyle] = [.body, .footnote, .title2]
        r.record(name, styles.map {
            row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(textStyle: $0, scale: .large)))
        })
    }
}
