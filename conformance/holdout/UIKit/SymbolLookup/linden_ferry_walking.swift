// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_linden_ferry_walking(_ r: Recorder) {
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
        "icloud.slash.fill", "checkmark.diamond", "rectangle.grid.1x2", "envelope.circle.fill",
        "play.rectangle.fill", "chevron.left.2", "sunrise", "chevron.up.circle.fill",
        "largecircle.fill.circle", "archivebox", "arrow.up.left.and.arrow.down.right", "hifispeaker",
        "wifi", "hare", "zzz", "arrow.up.and.down.text.horizontal",
        "minus", "clock", "folder.badge.plus", "flame.fill",
        "photo.stack.fill", "camera.fill", "arrow.counterclockwise", "italic",
        "icloud.and.arrow.down.fill", "bell.slash", "gearshape.arrow.trianglehead.2.clockwise.rotate.90", "chart.bar.xaxis",
        "trophy", "mail"]
    for name in names {
        let styles: [UIFont.TextStyle] = [.subheadline, .title1, .caption2]
        r.record(name, styles.map {
            row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(textStyle: $0, scale: .small)))
        })
    }
}
