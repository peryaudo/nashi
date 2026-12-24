// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_compile_accessibility_element(_ r: Recorder) {
    let stack = VStack { Text("one"); Text("two") }
    _ = stack.accessibilityElement()
    _ = stack.accessibilityElement(children: .ignore)
    _ = stack.accessibilityElement(children: .combine)
    _ = stack.accessibilityElement(children: .contain)
    r.record("compiles", true)
}
