// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_linden_lantern_sleeping(_ r: Recorder) {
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
        "xmark.bin.fill", "arrow.up.circle.fill", "text.page", "paintpalette",
        "photo.stack", "tablecells", "books.vertical", "star",
        "bubble.right.fill", "text.viewfinder", "5.arrow.trianglehead.clockwise", "arrow.2.circlepath",
        "lock.circle.fill", "arrow.turn.up.left", "rectangle.and.text.magnifyingglass", "questionmark.folder",
        "play", "arrow.up.right", "delete.left.fill", "wrench.and.screwdriver.fill",
        "gearshape.2", "building.2.crop.circle", "list.bullet.rectangle.portrait", "square.stack.fill",
        "note.text", "network.badge.shield.half.filled", "square.and.arrow.up.circle.fill", "folder.badge.minus",
        "minus.circle.fill", "person.badge.key"]
    for name in names {
        let points: [CGFloat] = [12, 20, 28]
        r.record(name, points.map { p -> [Any] in
            let font = UIFont.systemFont(ofSize: p, weight: .regular)
            return row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(font: font, scale: .small)))
        })
    }
}
