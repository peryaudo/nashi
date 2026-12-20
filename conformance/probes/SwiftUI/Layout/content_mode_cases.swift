// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_content_mode_cases(_ r: Recorder) {
    r.record("order", ContentMode.allCases.map { $0 == .fit ? "fit" : "fill" })
}
