// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/SwiftUI/FormControls.md, "UIKit controls". What is left out is in
// docs/known-gaps/SwiftUI/FormControls.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UIControl)
open class UIControl: UIView {
    public override init(frame: CGRect) { nashiUnimplemented("UIControl.init(frame:)") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIControl.init(coder:)") }
}

@MainActor
@objc(UISwitch)
open class UISwitch: UIControl {
    open var isOn: Bool {
        get { nashiUnimplemented("UISwitch.isOn") }
        set { nashiUnimplemented("UISwitch.isOn") }
    }
}

@MainActor
@objc(UISlider)
open class UISlider: UIControl {
    open var value: Float {
        get { nashiUnimplemented("UISlider.value") }
        set { nashiUnimplemented("UISlider.value") }
    }
    open var minimumValue: Float {
        get { nashiUnimplemented("UISlider.minimumValue") }
        set { nashiUnimplemented("UISlider.minimumValue") }
    }
    open var maximumValue: Float {
        get { nashiUnimplemented("UISlider.maximumValue") }
        set { nashiUnimplemented("UISlider.maximumValue") }
    }
}

@MainActor
@objc(UISegmentedControl)
open class UISegmentedControl: UIControl {
    open var selectedSegmentIndex: Int {
        get { nashiUnimplemented("UISegmentedControl.selectedSegmentIndex") }
        set { nashiUnimplemented("UISegmentedControl.selectedSegmentIndex") }
    }
    open var numberOfSegments: Int { nashiUnimplemented("UISegmentedControl.numberOfSegments") }
    open func titleForSegment(at segment: Int) -> String? { nashiUnimplemented("UISegmentedControl.titleForSegment(at:)") }
}
