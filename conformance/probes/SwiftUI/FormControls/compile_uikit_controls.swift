// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_FormControls_compile_uikit_controls(_ r: Recorder) {
    let reference = { (coder: NSCoder, toggle: UISwitch, slider: UISlider, picker: UISegmentedControl) in
        let _: UIControl = UIControl(frame: .zero)
        let _: UIControl? = UIControl(coder: coder)
        let _: UIControl = toggle
        let _: UIControl = slider
        let _: UIControl = picker
        let _: Bool = toggle.isOn
        toggle.isOn = true
        let _: Float = slider.value
        let _: Float = slider.minimumValue
        let _: Float = slider.maximumValue
        slider.value = 0.5
        slider.minimumValue = 0
        slider.maximumValue = 1
        let _: Int = picker.selectedSegmentIndex
        picker.selectedSegmentIndex = 0
        let _: Int = picker.numberOfSegments
        let _: String? = picker.titleForSegment(at: 0)
    }
    _ = reference
    r.record("compiles", true)
}
