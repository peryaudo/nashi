// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_TextFields_compile_input_traits(_ r: Recorder) {
    func reference(_ view: Text) -> some View {
        let choices: [TextInputAutocapitalization?] = [.never, .words, .sentences, .characters, nil,
            TextInputAutocapitalization(.words)]
        return view.keyboardType(.emailAddress).textInputAutocapitalization(choices[0])
    }
    _ = reference
    r.record("compiles", true)
}
