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
private func visibleLabels(_ bar: UINavigationBar, text: String) -> [UILabel] {
    var labels: [UILabel] = []
    func visit(_ view: UIView) {
        guard !view.isHidden, view.alpha != 0 else { return }
        if let label = view as? UILabel, label.text == text { labels.append(label) }
        for child in view.subviews { visit(child) }
    }
    visit(bar)
    return labels
}

private struct FitCalibration {
    let backFont: UIFont
    let inlineFont: UIFont
    let labelFrame: CGRect
    let buttonFrame: CGRect
}

@MainActor
private func calibrate(_ title: String) -> FitCalibration? {
    let root = UIViewController()
    root.title = "Library"
    root.navigationItem.backButtonTitle = title
    let top = UIViewController()
    top.title = "Map"
    let nav = UINavigationController(rootViewController: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    nav.pushViewController(top, animated: false)
    ProbeRunLoop.run(for: 0.06)
    let bar = nav.navigationBar
    guard let back = visibleLabels(bar, text: title).first, let backFont = back.font,
          let inline = visibleLabels(bar, text: "Map").first, let inlineFont = inline.font,
          let button = leadingHitFrame(bar) else { return nil }
    return FitCalibration(backFont: backFont, inlineFont: inlineFont,
                          labelFrame: back.convert(back.bounds, to: bar), buttonFrame: button)
}

@MainActor
private func backLayout(_ r: Recorder, _ bar: UINavigationBar, title: String, calibration: FitCalibration) {
    r.record("actualBarWidth", Double(bar.bounds.width), as: .geometry)
    let requestedFont = UIFont.systemFont(ofSize: 17)
    let semiboldFont = UIFont.systemFont(ofSize: 17, weight: .semibold)
    let requested = (title as NSString).size(withAttributes: [.font: requestedFont])
    measure(r, "requestedTitle", requested.width, requested.height, length: title.utf16.count)
    let semibold = (title as NSString).size(withAttributes: [.font: semiboldFont])
    measure(r, "requestedSemibold", semibold.width, semibold.height, length: title.utf16.count)
    let inline = bar.topItem?.title ?? ""
    let inlineRegular = (inline as NSString).size(withAttributes: [.font: requestedFont])
    measure(r, "inlineTitle", inlineRegular.width, inlineRegular.height, length: inline.utf16.count)
    let inlineSemibold = (inline as NSString).size(withAttributes: [.font: semiboldFont])
    measure(r, "inlineSemibold", inlineSemibold.width, inlineSemibold.height, length: inline.utf16.count)

    let font = calibration.backFont
    let backSize = (title as NSString).size(withAttributes: [.font: font])
    recordDescriptor(r, "calibratedBack", font)
    measure(r, "calibratedBack.measured", backSize.width, backSize.height, length: title.utf16.count)
    measure(r, "calibratedBack.frameSize", calibration.labelFrame.width, calibration.labelFrame.height, length: title.utf16.count)
    measure(r, "calibratedBack.origin", calibration.labelFrame.minX, calibration.labelFrame.minY)
    measure(r, "calibratedBack.metrics", font.ascender, -font.descender)
    measure(r, "calibratedBack.lineHeight", 0, font.lineHeight)
    measure(r, "calibratedButtonSize", calibration.buttonFrame.width, calibration.buttonFrame.height)
    let inlineSize = (inline as NSString).size(withAttributes: [.font: calibration.inlineFont])
    measure(r, "calibratedInline.measured", inlineSize.width, inlineSize.height, length: inline.utf16.count)
    recordDescriptor(r, "calibratedInline", calibration.inlineFont)

    let inlineLabels = visibleLabels(bar, text: inline)
    r.record("inlineLabelCount", inlineLabels.count)
    if let label = inlineLabels.first, let inlineFont = label.font {
        let frame = label.convert(label.bounds, to: bar)
        let measured = (inline as NSString).size(withAttributes: [.font: inlineFont])
        recordDescriptor(r, "inlineLabel0", inlineFont)
        measure(r, "inlineLabel0.measured", measured.width, measured.height, length: inline.utf16.count)
        measure(r, "inlineLabel0.frameSize", frame.width, frame.height, length: inline.utf16.count)
    }
    guard let button = leadingHitFrame(bar) else {
        r.record("buttonFound", false)
        return
    }
    r.record("buttonFound", true)
    measure(r, "combinedButtonOrigin", button.minX, button.minY)
    // The earlier width sweep observed two outer margins and two 12-point title gaps.
    // Using the calibrated button width includes the bar's own padding and pixel rounding.
    let margin = button.minX - bar.bounds.minX
    let required = calibration.buttonFrame.width + inlineSize.width + 2 * margin + 24
    measure(r, "requiredTotalWidth", required, 0)
    let fits = bar.bounds.width >= required
    let backLabels = visibleLabels(bar, text: title)
    r.record("labelCountMatchesFitBudget", backLabels.count == (fits ? 1 : 0))
    let expectedWidth = fits ? calibration.buttonFrame.width : calibration.buttonFrame.height
    r.record("buttonWidthMatchesFitBudget", abs(button.width - expectedWidth) <= 1)
    r.record("buttonHeight", Double(button.height), as: .geometry)
    r.record("shownBackLabelMatchesCalibration", backLabels.allSatisfy { label in
        guard let actual = label.font else { return false }
        let size = (title as NSString).size(withAttributes: [.font: actual])
        let frame = label.convert(label.bounds, to: bar)
        return actual.fontDescriptor.symbolicTraits == font.fontDescriptor.symbolicTraits &&
            actual.pointSize == font.pointSize && abs(size.width - backSize.width) <= 1 &&
            abs(frame.width - calibration.labelFrame.width) <= 1 &&
            abs(frame.height - calibration.labelFrame.height) <= 1
    })
}

@MainActor
func probe_UIKit_SystemFont_navigation_font_fit_chapter_fine_409(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Library"
    let nav = UINavigationController(rootViewController: a)
    let b = UIViewController()
    b.view.backgroundColor = .white
    b.title = "Chapter"
    a.navigationItem.backButtonTitle = "Return to the previous chapter"
    guard let calibration = calibrate("Return to the previous chapter") else {
        r.record("calibrationAvailable", false)
        return
    }
    r.record("calibrationAvailable", true)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 409, height: 874))
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    nav.pushViewController(b, animated: false)
    ProbeRunLoop.run(for: 0.06)
    if let title = a.navigationItem.backButtonTitle { backLayout(r, nav.navigationBar, title: title, calibration: calibration) }
}
