// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationView_body_kind(_ r: Recorder) {
    r.record("isNever", NavigationView<Text>.Body.self == Never.self)
}
