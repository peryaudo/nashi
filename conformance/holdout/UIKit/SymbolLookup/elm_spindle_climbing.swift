// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_elm_spindle_climbing(_ r: Recorder) {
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
        "livephoto.slash", "arrow.up.arrow.down", "video.fill", "square.and.arrow.up",
        "chevron.left.forwardslash.chevron.right", "sidebar.left", "rectangle.compress.vertical", "tray.fill",
        "record.circle", "arrow.up", "exclamationmark.bubble", "xmark.square",
        "tag", "wand.and.stars", "rectangle.on.rectangle", "apps.iphone"]
    for name in names {
        let view = UIImageView(image: UIImage(systemName: name))
        view.preferredSymbolConfiguration = nil
        view.sizeToFit()
        r.record(name, [size(view.frame.size), size(view.intrinsicContentSize)])
    }
}
