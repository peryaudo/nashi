// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_EnvironmentActions_phase_order(_ r: Recorder) {
    let all: [ScenePhase] = [.active, .background, .inactive]
    r.record("sorted", all.sorted().map { String(describing: $0) })
    r.record("less", all.map { left in all.map { left < $0 } })
    r.record("lessOrEqual", all.map { left in all.map { left <= $0 } })
    r.record("largest", all.max().map { String(describing: $0) })
    r.record("smallest", all.min().map { String(describing: $0) })
    r.record("distinct", Set(all + all).count)
}
