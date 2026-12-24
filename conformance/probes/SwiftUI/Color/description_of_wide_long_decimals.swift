// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_description_of_wide_long_decimals(_ r: Recorder) {
    r.record("thirds", Color(.displayP3, red: 1.0 / 3, green: 2.0 / 3, blue: 0.1).description)
    r.record("faded", Color(.displayP3, red: 0.123456789, green: 1.0 / 7, blue: 1.1, opacity: 1.0 / 3).description)
}
