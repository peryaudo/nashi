// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_yarrow_spindle_walking(_ r: Recorder) {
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
        "xmark.shield", "arrow.2.squarepath", "book", "bold",
        "arrow.2.circlepath.circle", "text.alignleft", "arrow.down.doc", "xmark.bin.fill",
        "arrow.up.circle.fill", "text.page", "paintpalette", "photo.stack",
        "tablecells", "books.vertical", "star", "bubble.right.fill",
        "text.viewfinder", "5.arrow.trianglehead.clockwise", "arrow.2.circlepath", "lock.circle.fill",
        "arrow.turn.up.left", "rectangle.and.text.magnifyingglass", "questionmark.folder", "play"]
    for name in names {
        let weights: [UIImage.SymbolWeight] = [.light, .semibold, .black]
        r.record(name, weights.map { w -> [Any] in
            let c = UIImage.SymbolConfiguration(scale: .large)
                .applying(UIImage.SymbolConfiguration(weight: w))
                .applying(UIImage.SymbolConfiguration(pointSize: 100))
            return row(UIImage(systemName: name, withConfiguration: c))
        })
    }
}
