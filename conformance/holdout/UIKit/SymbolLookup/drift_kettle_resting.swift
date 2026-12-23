// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_drift_kettle_resting(_ r: Recorder) {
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
        "photo.fill", "arrow.uturn.backward", "rectangle.stack.badge.person.crop.fill", "quote.bubble.fill",
        "text.magnifyingglass", "figure.climbing", "film", "xmark",
        "battery.100", "mountain.2.fill", "calendar.badge.clock", "line.3.horizontal.decrease",
        "checkmark.circle", "info.circle.fill", "document.on.document", "arrowshape.turn.up.left.circle.fill",
        "square.grid.2x2.fill", "folder", "circle.hexagongrid", "doc.text.magnifyingglass",
        "sun.max.fill", "arrow.triangle.2.circlepath", "square.stack.3d.up", "repeat.1",
        "questionmark.app", "envelope.circle", "wifi.exclamationmark", "internaldrive",
        "mappin.and.ellipse", "bell.badge.fill"]
    for name in names {
        let styles: [UIFont.TextStyle] = [.headline, .largeTitle, .caption1]
        r.record(name, styles.map {
            row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(textStyle: $0, scale: .large)))
        })
    }
}
