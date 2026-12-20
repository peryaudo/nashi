// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_spacer_min_length(_ r: Recorder) {
    r.record("values", [Spacer().minLength, Spacer(minLength: 0).minLength, Spacer(minLength: 20).minLength].map { $0.map { Double($0) } })
}
