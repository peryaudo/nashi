// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_EnvironmentActions_granite_heron_valley(_ r: Recorder) {
    let mixed: [ScenePhase] = [.inactive, .active, .inactive, .background]
    r.record("sorted", mixed.sorted().map { String(describing: $0) })
    r.record("descending", mixed.sorted(by: >).map { String(describing: $0) })
    r.record("range", (ScenePhase.background...ScenePhase.active).contains(.inactive))
    r.record("equalPairs", zip(mixed, mixed.reversed()).map { $0 == $1 })
}
