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
    var segmentTitles: [String] = []
    var segmentFrames: [CGRect] = []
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
