// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_description_of_white_and_hsb(_ r: Recorder) {
    r.record("white", Color(white: 0.5).description)
    r.record("hsb", Color(hue: 0.3, saturation: 0.6, brightness: 0.8, opacity: 0.25).description)
}
