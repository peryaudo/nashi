// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_TextFields_capitalization_from_uikit(_ r: Recorder) {
    let types: [UITextAutocapitalizationType] = [.none, .words, .sentences, .allCharacters]
    r.record("made", types.map { TextInputAutocapitalization($0) != nil })
}
