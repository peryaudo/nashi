// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_focus_plain_kinds(_ r: Recorder) {
    let responders: [UIResponder] = [UIResponder(), UIControl(frame: .zero), UILabel(frame: .zero), UIImageView(frame: .zero)]
    for (index, responder) in responders.enumerated() {
        r.record("defaults\(index)", [responder.canBecomeFirstResponder, responder.canResignFirstResponder, responder.isFirstResponder])
        r.record("calls\(index)", [responder.becomeFirstResponder(), responder.resignFirstResponder(), responder.isFirstResponder])
    }
}
