// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UISegmentedControl_compile_members(_ r: Recorder) {
    let reference = { (picker: UISegmentedControl) in
        let _: UIControl = picker
        let _: Int = picker.selectedSegmentIndex
        picker.selectedSegmentIndex = 0
        let _: Int = picker.numberOfSegments
        let _: String? = picker.titleForSegment(at: 0)
    }
    _ = reference
    r.record("compiles", true)
}
