// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_description_of_spaces_and_range(_ r: Recorder) {
    r.record("linear", Color(.sRGBLinear, red: 0.2, green: 0.4, blue: 0.6).description)
    r.record("wide", Color(.displayP3, red: 0.2, green: 0.4, blue: 0.6).description)
    r.record("beyond", Color(red: -0.5, green: 1.5, blue: 0.5).description)
    r.record("interpolated", "\(Color(red: 0, green: 1, blue: 1))")
}
