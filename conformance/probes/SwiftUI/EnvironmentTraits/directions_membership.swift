// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_EnvironmentTraits_directions_membership(_ r: Recorder) {
    let declared: [LayoutDirection] = [.leftToRight, .rightToLeft]
    let values = Array(LayoutDirection.allCases)
    r.record("positions", declared.map { values.firstIndex(of: $0) ?? -1 })
    r.record("uniqueCount", Set(values).count)
}
