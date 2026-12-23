// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_without_point_size_and_weight_from_font(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func compact(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    let source = UIImage.SymbolConfiguration(font: UIFont.systemFont(ofSize: 28, weight: .bold), scale: .large)
    let result = source.configurationWithoutPointSizeAndWeight()
    let others: [(String, UIImage.SymbolConfiguration)] = [
        ("source", source), ("unspecified", .unspecified), ("scaleSmall", UIImage.SymbolConfiguration(scale: .small)), ("scaleLarge", UIImage.SymbolConfiguration(scale: .large)),
        ("style", UIImage.SymbolConfiguration(textStyle: .title1)), ("point", UIImage.SymbolConfiguration(pointSize: 28)), ("weight", UIImage.SymbolConfiguration(weight: .bold)),
        ("pointScale", UIImage.SymbolConfiguration(pointSize: 28, weight: .unspecified, scale: .large)), ("pointWeight", UIImage.SymbolConfiguration(pointSize: 28, weight: .bold))]
    for (name, other) in others {
        r.record(name, result == other)
    }
    r.record("identical", result === source)
    r.record("image", compact(sym("trash", result)))
}
