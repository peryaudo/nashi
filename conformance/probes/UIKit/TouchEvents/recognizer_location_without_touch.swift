// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_recognizer_location_without_touch(_ r: Recorder) {
    let g = UITapGestureRecognizer()
    r.record("location", g.location(ofTouch: 0, in: nil))
}
