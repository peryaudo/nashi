// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class TouchLifetimeDelegate: NSObject, UIGestureRecognizerDelegate {}

@MainActor
func probe_UIKit_TouchEvents_recognizer_delegate_lifetime(_ r: Recorder) {
    let g = UITapGestureRecognizer()
    var delegate: TouchLifetimeDelegate? = TouchLifetimeDelegate()
    g.delegate = delegate
    r.record("assigned", g.delegate === delegate)
    delegate = nil
    r.record("released", g.delegate == nil)
}
