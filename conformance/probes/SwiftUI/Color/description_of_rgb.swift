// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_description_of_rgb(_ r: Recorder) {
    r.record("opaque", Color(red: 0.2, green: 0.4, blue: 0.6).description)
    r.record("faded", Color(red: 1, green: 0, blue: 0, opacity: 0.5).description)
    r.record("rounding", Color(red: 0.001, green: 0.5, blue: 0.999).description)
}
