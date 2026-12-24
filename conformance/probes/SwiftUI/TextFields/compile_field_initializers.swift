// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_TextFields_compile_field_initializers(_ r: Recorder) {
    func reference(_ text: Binding<String>, title: String) {
        let prompt: Text? = Text("P")
        _ = TextField("Key", text: text)
        _ = TextField(title, text: text)
        _ = TextField("Key", text: text, prompt: prompt)
        _ = TextField(title, text: text, prompt: nil)
        _ = TextField(text: text) { Text("L") }
        _ = TextField(text: text, prompt: prompt) { Text("L") }
        _ = SecureField("Key", text: text)
        _ = SecureField(title, text: text)
        _ = SecureField("Key", text: text, prompt: prompt)
        _ = SecureField(title, text: text, prompt: nil)
        _ = SecureField(text: text) { Text("L") }
        _ = SecureField(text: text, prompt: prompt) { Text("L") }
    }
    _ = reference
    r.record("compiles", true)
}
