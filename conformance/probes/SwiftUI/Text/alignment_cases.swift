// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_Text_alignment_cases(_ r: Recorder) {
    r.record("cases", TextAlignment.allCases.map { String(describing: $0) })
}
