// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_garnet_mason_resting(_ r: Recorder) {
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
        "qrcode.viewfinder", "character.book.closed", "globe", "list.dash.header.rectangle",
        "c.circle", "doc.viewfinder", "doc.badge.plus", "faxmachine",
        "3.circle", "shield.slash", "info.circle", "flag",
        "stop.circle", "arrow.up.arrow.down.circle", "arrow.clockwise", "eye",
        "cloud.sun", "wifi.exclamationmark.circle", "forward.end.fill", "arrow.triangle.2.circlepath.icloud",
        "at", "doc.on.doc.fill", "xmark.bin", "arrow.uturn.right"]
    for name in names {
        let weights: [UIImage.SymbolWeight] = [.bold, .ultraLight, .regular]
        r.record(name, weights.map { w -> [Any] in
            let c = UIImage.SymbolConfiguration(scale: .small)
                .applying(UIImage.SymbolConfiguration(weight: w))
                .applying(UIImage.SymbolConfiguration(pointSize: 17))
            return row(UIImage(systemName: name, withConfiguration: c))
        })
    }
}
