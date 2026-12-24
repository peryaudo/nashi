// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/SwiftUI/FormControls.md, "UIKit controls". What is left out is in
// docs/known-gaps/SwiftUI/FormControls.md.
import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime
internal import NashiFontBackend

@MainActor
@objc(UIControl)
open class UIControl: UIView {
    // TextInput: default and assignment recorded by the control_enabled probes.
    open var isEnabled: Bool = true {
        didSet {
            if oldValue != isEnabled { enabledDidChange() }
        }
    }
    internal func enabledDidChange() {}

    public override init(frame: CGRect) { super.init(frame: frame) }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIControl.init(coder:)") }
}

@MainActor
@objc(UISwitch)
open class UISwitch: UIControl {
    open var isOn = false
    internal override var accessibilityDefaults: AccessibilityDefaults {
        AccessibilityDefaults(isElement: true, value: isOn ? "1" : "0", traits: [.button, .toggleButton])
    }
}

@MainActor
@objc(UISlider)
open class UISlider: UIControl {
    private var storedValue: Float = 0
    open var value: Float {
        get { storedValue }
        set { storedValue = newValue.isNaN ? minimumValue : min(maximumValue, max(minimumValue, newValue)) }
    }
    open var minimumValue: Float = 0 { didSet { value = storedValue } }
    open var maximumValue: Float = 1 { didSet { value = storedValue } }
    internal override var accessibilityDefaults: AccessibilityDefaults {
        let fraction = (Double(value) - Double(minimumValue)) / (Double(maximumValue) - Double(minimumValue))
        let percent = fraction.isFinite ? "\(Int((fraction * 100).rounded()))%" : nil
        return AccessibilityDefaults(isElement: true, value: percent, traits: .adjustable)
    }
}

@MainActor
@objc(UISegmentedControl)
open class UISegmentedControl: UIControl {
    open var selectedSegmentIndex = -1
    fileprivate var segmentTitles: [String] = []
    fileprivate var segmentFrames: [CGRect] = []
    // One element for each segment, recorded in the first app's launch tree.
    internal override var listedAccessibilityElements: [ListedAccessibilityElement]? {
        guard UIView.servesAccessibility else { return nil }
        return zip(segmentTitles, segmentFrames).enumerated().map { index, segment in
            ListedAccessibilityElement(label: segment.0, value: "",
                                       traits: index == selectedSegmentIndex ? [.button, .selected] : .button,
                                       frame: screenRect(segment.1))
        }
    }
    open var numberOfSegments: Int { segmentTitles.count }
    open func titleForSegment(at segment: Int) -> String? {
        guard segment >= 0, !segmentTitles.isEmpty else { return nil }
        return segmentTitles[min(segment, segmentTitles.count - 1)]
    }
}

// Nashi-owned Swift ABI entry points for the hosted controls in SwiftUI.
@_silgen_name("_NashiAccessibilityClientArrived")
@usableFromInline
@MainActor
internal func nashiAccessibilityClientArrived() -> Bool { UIView.accessibilityClientArrived }

@_silgen_name("_NashiConfigureHostedSwitch")
@usableFromInline
@MainActor
internal func nashiConfigureHostedSwitch(_ control: UISwitch) {
    control.reportsNilTint = true
}

@_silgen_name("_NashiSetSegments")
@usableFromInline
@MainActor
internal func nashiSetSegments(_ control: UISegmentedControl, _ titles: [String], _ frames: [CGRect]) {
    control.segmentTitles = titles
    control.segmentFrames = frames
}

// The track, selected segment and titles, in a layer so that no view is added. The colors are those of
// SwiftUI/SystemFont/dark_picker_progress_points and segmented_picker_tinted.
@_silgen_name("_NashiDrawSegments")
@usableFromInline
@MainActor
internal func nashiDrawSegments(_ control: UISegmentedControl, dark: Bool) {
    let size = CGSize(width: control.bounds.width, height: control.segmentFrames.map(\.maxY).max() ?? 0)
    let scale = UIScreen.main.scale
    guard size.width > 0, size.height > 0, size.width.isFinite, size.height.isFinite,
          size.width * scale <= 16_384, size.height * scale <= 16_384 else { return }
    guard let context = CGContext(data: nil, width: Int((size.width * scale).rounded(.up)),
                                  height: Int((size.height * scale).rounded(.up)), bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { nashiUnimplemented("UISegmentedControl drawing") }
    context.scaleBy(x: scale, y: scale)
    let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
    func fill(_ color: UIColor, capsule rect: CGRect) {
        guard rect.width > 0, rect.height > 0 else { return }
        context.setFillColor(color.resolvedColor(with: traits).cgColor)
        let radius = min(rect.width, rect.height) / 2
        context.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
        context.fillPath()
    }
    fill(.tertiarySystemFill, capsule: CGRect(origin: .zero, size: size))
    for (index, segment) in zip(control.segmentTitles, control.segmentFrames).enumerated() {
        let (title, frame) = segment
        let selected = index == control.selectedSegmentIndex
        if selected {
            fill(dark ? UIColor(red: 90.0 / 255, green: 90.0 / 255, blue: 95.0 / 255, alpha: 1) : .white, capsule: frame.insetBy(dx: 2, dy: 2))
        }
        let font = UIFont.systemFont(ofSize: 13, weight: selected ? .semibold : .regular)
        let width = (font.runs(title) ?? [(font.face, title)]).reduce(0) {
            $0 + $1.face.drawnAdvance($1.text) * font.pointSize / CGFloat($1.face.units)
        }
        context.saveGState()
        context.clip(to: frame)
        context.setFillColor(UIColor.label.resolvedColor(with: traits).cgColor)
        context.translateBy(x: max(frame.minX, frame.midX - width / 2),
                            y: size.height - frame.midY - (font.ascender + font.descender) / 2)
        if !title.isEmpty { nashiFillText(title, font: font, in: context, member: "UISegmentedControl drawing") }
        context.restoreGState()
    }
    let layer = CALayer()
    layer.frame = CGRect(origin: .zero, size: size)
    layer.contentsScale = scale
    layer.contents = context.makeImage()
    control.layer.addSublayer(layer)
}
