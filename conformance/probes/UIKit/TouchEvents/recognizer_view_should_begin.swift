// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_recognizer_view_should_begin(_ r: Recorder) {
    let view = UIView()
    let gesture = UITapGestureRecognizer()
    r.record("detached", view.gestureRecognizerShouldBegin(gesture))
    view.addGestureRecognizer(gesture)
    r.record("attached", view.gestureRecognizerShouldBegin(gesture))
}
