// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/SwiftUI/FormControls.md, "UIKit controls". What is left out is in
// docs/known-gaps/SwiftUI/FormControls.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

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
    internal override var preliminaryFocusEligibilityChecks: Int { self is UIKeyInput ? 4 : 0 }

    public override init(frame: CGRect) { super.init(frame: frame) }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIControl.init(coder:)") }
}

@MainActor
@objc(UISwitch)
open class UISwitch: UIControl {
    open var isOn = false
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

}

@MainActor
@objc(UISegmentedControl)
open class UISegmentedControl: UIControl {
    open var selectedSegmentIndex = -1
    fileprivate var segmentTitles: [String] = []
    open var numberOfSegments: Int { segmentTitles.count }
    open func titleForSegment(at segment: Int) -> String? {
        guard segment >= 0, !segmentTitles.isEmpty else { return nil }
        return segmentTitles[min(segment, segmentTitles.count - 1)]
    }
}

// Nashi-owned Swift ABI entry points for the hosted controls in SwiftUI.
@_silgen_name("_NashiConfigureHostedSwitch")
@usableFromInline
@MainActor
internal func nashiConfigureHostedSwitch(_ control: UISwitch) {
    control.reportsNilTint = true
}

@_silgen_name("_NashiSetSegmentTitles")
@usableFromInline
@MainActor
internal func nashiSetSegmentTitles(_ control: UISegmentedControl, _ titles: [String]) {
    control.segmentTitles = titles
}
