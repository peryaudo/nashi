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
private func leadingHitFrame(_ bar: UINavigationBar) -> CGRect? {
    let point = CGPoint(x: bar.bounds.minX + 24, y: bar.bounds.minY + 20)
    guard let seed = bar.hitTest(point, with: nil), seed !== bar else { return nil }
    let initial = seed.convert(seed.bounds, to: bar)
    guard initial.width < bar.bounds.width else { return nil }
    var combined = initial
    for y in [CGFloat(8), 20, 32] {
        for x in stride(from: initial.minX + 4, to: initial.maxX, by: 4) {
            guard let hit = bar.hitTest(CGPoint(x: x, y: y), with: nil), hit !== bar else { continue }
            let frame = hit.convert(hit.bounds, to: bar)
            if frame.width < bar.bounds.width && initial.intersects(frame) { combined = combined.union(frame) }
        }
    }
    return combined
}

@MainActor
private func backLayout(_ r: Recorder, _ bar: UINavigationBar, title: String) {
    r.record("actualBarWidth", Double(bar.bounds.width), as: .geometry)
    let requestedFont = UIFont.systemFont(ofSize: 17)
    let semiboldFont = UIFont.systemFont(ofSize: 17, weight: .semibold)
    let requested = (title as NSString).size(withAttributes: [.font: requestedFont])
    measure(r, "requestedTitle", requested.width, requested.height, length: title.utf16.count)
    let semibold = (title as NSString).size(withAttributes: [.font: semiboldFont])
    measure(r, "requestedSemibold", semibold.width, semibold.height, length: title.utf16.count)
    if let inline = bar.topItem?.title {
        let size = (inline as NSString).size(withAttributes: [.font: requestedFont])
        measure(r, "inlineTitle", size.width, size.height, length: inline.utf16.count)
        let semibold = (inline as NSString).size(withAttributes: [.font: semiboldFont])
        measure(r, "inlineSemibold", semibold.width, semibold.height, length: inline.utf16.count)
    }
    var count = 0
    var inlineCount = 0
    func visit(_ view: UIView) {
        if let label = view as? UILabel, label.text == title, let font = label.font {
            let prefix = "backLabel" + String(count)
            count += 1
            recordDescriptor(r, prefix, font)
            let frame = label.convert(label.bounds, to: bar)
            let size = (title as NSString).size(withAttributes: [.font: font])
            measure(r, prefix + ".measured", size.width, size.height, length: title.utf16.count)
            measure(r, prefix + ".frameSize", frame.width, frame.height, length: title.utf16.count)
            measure(r, prefix + ".origin", frame.minX, frame.minY)
            measure(r, prefix + ".metrics", font.ascender, -font.descender)
            measure(r, prefix + ".lineHeight", 0, font.lineHeight)
        }
        if let label = view as? UILabel, let inline = bar.topItem?.title,
           label.text == inline, let font = label.font {
            let prefix = "inlineLabel" + String(inlineCount)
            inlineCount += 1
            let frame = label.convert(label.bounds, to: bar)
            let measured = (inline as NSString).size(withAttributes: [.font: font])
            recordDescriptor(r, prefix, font)
            measure(r, prefix + ".measured", measured.width, measured.height, length: inline.utf16.count)
            measure(r, prefix + ".frameSize", frame.width, frame.height, length: inline.utf16.count)
        }
        for child in view.subviews { visit(child) }
    }
    visit(bar)
    r.record("backLabelCount", count)
    r.record("inlineLabelCount", inlineCount)
    if let frame = leadingHitFrame(bar) {
        measure(r, "combinedButtonSize", frame.width, frame.height)
        measure(r, "combinedButtonOrigin", frame.minX, frame.minY)
    }
}

@MainActor
func probe_UIKit_SystemFont_navigation_font_fit_chapter_fine_412(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Library"
    let nav = UINavigationController(rootViewController: a)
    let b = UIViewController()
    b.view.backgroundColor = .white
    b.title = "Chapter"
    a.navigationItem.backButtonTitle = "Return to the previous chapter"
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 412, height: 874))
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    nav.pushViewController(b, animated: false)
    ProbeRunLoop.run(for: 0.06)
    if let title = a.navigationItem.backButtonTitle { backLayout(r, nav.navigationBar, title: title) }
}
