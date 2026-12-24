// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_description_of_resolved(_ r: Recorder) {
    r.record("opaque", Color.Resolved(red: 0.2, green: 0.4, blue: 0.6).description)
    r.record("beyond", Color.Resolved(colorSpace: .sRGBLinear, red: -0.5, green: 1.5, blue: 1.0 / 3.0, opacity: 0.5).description)
}
