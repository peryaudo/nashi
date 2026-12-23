// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_nutmeg_mason_resting(_ r: Recorder) {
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
        "rectangle.and.pencil.and.ellipsis", "questionmark", "play.circle.fill", "pin.fill",
        "arrow.clockwise.icloud", "checkmark.square.fill", "photo.badge.plus", "xmark.octagon.fill",
        "chevron.backward", "tray.full", "laptopcomputer.and.arrow.down", "checkmark.shield",
        "network.slash", "rectangle", "person", "person.badge.plus",
        "trash.circle", "pin.slash", "bird", "newspaper",
        "dot.radiowaves.right", "checkmark.seal", "2.circle", "arrow.turn.down.right"]
    for name in names {
        let weights: [UIImage.SymbolWeight] = [.thin, .medium, .heavy]
        r.record(name, weights.map { w -> [Any] in
            let c = UIImage.SymbolConfiguration(scale: .small)
                .applying(UIImage.SymbolConfiguration(weight: w))
                .applying(UIImage.SymbolConfiguration(pointSize: 100))
            return row(UIImage(systemName: name, withConfiguration: c))
        })
    }
}
