// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_lichen_cellar_walking(_ r: Recorder) {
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
        "faxmachine", "3.circle", "shield.slash", "info.circle",
        "flag", "stop.circle", "arrow.up.arrow.down.circle", "arrow.clockwise",
        "eye", "cloud.sun", "wifi.exclamationmark.circle", "forward.end.fill",
        "arrow.triangle.2.circlepath.icloud", "at", "doc.on.doc.fill", "xmark.bin",
        "arrow.uturn.right", "pause.fill", "speaker", "chevron.up.circle",
        "minus.square.fill", "globe.europe.africa", "key", "gobackward",
        "slowmo", "arrow.up.forward.square", "triangle.fill", "arrow.left.arrow.right",
        "line.3.horizontal", "exclamationmark.circle"]
    for name in names {
        let styles: [UIFont.TextStyle] = [.body, .footnote, .title2]
        r.record(name, styles.map {
            row(UIImage(systemName: name, withConfiguration: UIImage.SymbolConfiguration(textStyle: $0, scale: .medium)))
        })
    }
}
