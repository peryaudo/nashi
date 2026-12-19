// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_recognizer_retention(_ r: Recorder) {
    var view: UIView? = UIView()
    var recognizer: UITapGestureRecognizer? = UITapGestureRecognizer()
    weak var weakRecognizer = recognizer
    weak var weakView = view
    view?.addGestureRecognizer(recognizer!)
    recognizer = nil
    r.record("viewRetainsRecognizer", weakRecognizer != nil)
    recognizer = weakRecognizer
    view = nil
    r.record("recognizerRetainsView", weakView != nil)
    r.record("detached", recognizer?.view == nil)
}
