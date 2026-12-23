// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_garnet_lantern_turning(_ r: Recorder) {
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
        "bolt.fill", "folder.fill", "filemenu.and.selection", "battery.100percent",
        "cube", "square.stack", "hand.raised.fill", "point.3.filled.connected.trianglepath.dotted",
        "leaf", "storefront", "figure.wave", "circle",
        "shield.checkered", "fork.knife", "inset.filled.leadinghalf.rectangle", "chart.pie.fill",
        "envelope", "hands.sparkles.fill", "externaldrive.fill.badge.icloud", "pencil.line",
        "repeat.circle.fill", "person.2", "repeat", "briefcase"]
    for name in names {
        let weights: [UIImage.SymbolWeight] = [.light, .semibold, .black]
        r.record(name, weights.map { w -> [Any] in
            let c = UIImage.SymbolConfiguration(scale: .medium)
                .applying(UIImage.SymbolConfiguration(weight: w))
                .applying(UIImage.SymbolConfiguration(pointSize: 17))
            return row(UIImage(systemName: name, withConfiguration: c))
        })
    }
}
