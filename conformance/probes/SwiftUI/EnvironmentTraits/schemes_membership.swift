// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_EnvironmentTraits_schemes_membership(_ r: Recorder) {
    let declared: [ColorScheme] = [.light, .dark]
    let values = Array(ColorScheme.allCases)
    r.record("positions", declared.map { values.firstIndex(of: $0) ?? -1 })
    r.record("uniqueCount", Set(values).count)
}
