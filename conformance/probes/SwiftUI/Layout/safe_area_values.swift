// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_safe_area_values(_ r: Recorder) {
    let members: [SafeAreaRegions] = [.container, .keyboard, .all]
    r.record("raw", members.map { String($0.rawValue) })
    r.record("unionIsAll", SafeAreaRegions.container.union(.keyboard) == .all)
}
