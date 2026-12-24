// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_TextFields_compile_axis_initializers(_ r: Recorder) {
    func reference(_ text: Binding<String>, title: String) {
        let prompt: Text? = Text("P")
        _ = TextField("Key", text: text, axis: .vertical)
        _ = TextField(title, text: text, axis: .horizontal)
        _ = TextField("Key", text: text, prompt: prompt, axis: .vertical)
        _ = TextField(title, text: text, prompt: nil, axis: .vertical)
        _ = TextField(text: text, axis: .vertical) { Text("L") }
        _ = TextField(text: text, prompt: prompt, axis: .horizontal) { Text("L") }
        let _: [Axis] = [.horizontal, .vertical]
    }
    _ = reference
    r.record("compiles", true)
}
