// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_TextFields_compile_styles(_ r: Recorder) {
    func reference(_ text: Binding<String>) -> some View {
        VStack {
            TextField("A", text: text).textFieldStyle(.automatic)
            TextField("B", text: text).textFieldStyle(.plain)
            TextField("C", text: text).textFieldStyle(.roundedBorder)
            TextField("D", text: text).textFieldStyle(DefaultTextFieldStyle())
            TextField("E", text: text).textFieldStyle(PlainTextFieldStyle())
            TextField("F", text: text).textFieldStyle(RoundedBorderTextFieldStyle())
        }
    }
    _ = reference
    r.record("compiles", true)
}
