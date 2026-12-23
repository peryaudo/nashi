// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_elm_ferry_sleeping(_ r: Recorder) {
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
        "magnifyingglass", "chevron.down.2", "box.truck", "text.book.closed",
        "ant", "face.smiling.inverse", "slider.horizontal.3", "cellularbars",
        "gauge.with.dots.needle.bottom.100percent", "face.smiling", "cup.and.saucer.fill", "lock.open",
        "chart.bar.fill", "trash.slash", "checkmark.icloud", "text.append",
        "shippingbox", "internaldrive.fill", "drop.fill", "photo.on.rectangle.angled",
        "bell.and.waves.left.and.right", "icloud.and.arrow.down", "chevron.right", "3.circle.fill"]
    for name in names {
        let weights: [UIImage.SymbolWeight] = [.medium, .heavy, .thin]
        r.record(name, weights.map { w -> [Any] in
            let c = UIImage.SymbolConfiguration(scale: .large)
                .applying(UIImage.SymbolConfiguration(weight: w))
                .applying(UIImage.SymbolConfiguration(pointSize: 17))
            return row(UIImage(systemName: name, withConfiguration: c))
        })
    }
}
