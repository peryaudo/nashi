// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private func rectValues(_ rect: CGRect) -> [Double] {
    [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
}
private func edgeValues(_ insets: UIEdgeInsets) -> [Double] {
    [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
}

private func measure(_ r: Recorder, _ key: String, _ width: CGFloat, _ height: CGFloat, length: Int = 0) {
    let w = Double(width)
    let h = Double(height)
    r.record(key, text: TextMeasurement(lines: [.init(location: 0, length: length, width: w, height: h)], width: w, height: h))
}

private func recordDescriptor(_ r: Recorder, _ key: String, _ font: UIFont) {
    let descriptor = font.fontDescriptor
    r.record(key + ".symbolicTraits", descriptor.symbolicTraits.rawValue)
    r.record(key + ".descriptorPointSize", Double(descriptor.pointSize))
    let weights: [UIFont.Weight] = [.regular, .medium, .semibold, .bold]
    let candidates = weights.map { UIFont.systemFont(ofSize: font.pointSize, weight: $0) }
    r.record(key + ".sameDescriptorTraitsAsWeights", candidates.map {
        $0.fontDescriptor.symbolicTraits == descriptor.symbolicTraits
    })
    r.record(key + ".sameFontAsWeights", candidates.map { $0 == font })
}

@MainActor
private func labels(_ r: Recorder, _ key: String, _ bar: UINavigationBar) {
    var index = 0
    let available = bar.bounds.inset(by: bar.safeAreaInsets)
    func visit(_ view: UIView) {
        if let label = view as? UILabel, let font = label.font {
            let prefix = key + "." + String(index)
            index += 1
            recordDescriptor(r, prefix, font)
            let text = label.text ?? ""
            let frame = label.convert(label.bounds, to: bar)
            let measured = (text as NSString).size(withAttributes: [.font: font])
            measure(r, prefix + ".measured", measured.width, measured.height, length: text.utf16.count)
            measure(r, prefix + ".label", frame.width, frame.height, length: text.utf16.count)
            let leading = frame.minX - available.minX
            let trailing = available.maxX - frame.maxX
            r.record(prefix + ".marginSigns", [leading < 0, trailing < 0])
            measure(r, prefix + ".margins", abs(leading), abs(trailing))
            if let container = label.superview {
                let slot = container.convert(container.bounds, to: bar)
                measure(r, prefix + ".container", slot.width, slot.height)
            }
            measure(r, prefix + ".verticalMetrics", font.ascender, -font.descender)
            measure(r, prefix + ".lineHeight", 0, font.lineHeight)
        }
        for child in view.subviews { visit(child) }
    }
    visit(bar)
    r.record(key + ".count", index)
}

@MainActor
func probe_UIKit_SystemFont_navigation_font_labels_custom_back_title(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Library"
    let nav = UINavigationController(rootViewController: a)
    let b = UIViewController()
    b.view.backgroundColor = .white
    b.title = "Chapter"
    a.navigationItem.backButtonTitle = "Return"
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    nav.pushViewController(b, animated: false)
    ProbeRunLoop.run(for: 0.06)
    labels(r, "shown", nav.navigationBar)
}
