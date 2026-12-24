// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_puffin_upon_headland(_ r: Recorder) {
    r.record("rgb", Color(.sRGB, red: 0.71, green: 0.13, blue: 0.38, opacity: 0.66).description)
    r.record("linear", Color(.sRGBLinear, white: 0.4).description)
    r.record("wide", Color(.displayP3, red: 1, green: 0, blue: 0).description)
    r.record("resolved", Color.Resolved(red: 0.9, green: 0.05, blue: 0.6, opacity: 0.1).description)
}
