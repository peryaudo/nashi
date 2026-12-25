// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

@MainActor
func probe_SwiftUI_ScrollPosition_value_equality_and_phase_descriptions(_ r: Recorder) {
    do {
        let phases: [ScrollPhase] = [.idle, .tracking, .interacting, .decelerating, .animating]
        r.record("scrolling", phases.map { $0.isScrolling })
        r.record("described", phases.map { String(describing: $0) })
        r.record("debug", phases.map { $0.debugDescription })
        r.record("equal", phases.map { $0 == .idle })
        r.record("distinct", Set(phases).count)
    }
    do {
        let modes: [ScrollDismissesKeyboardMode] = [.automatic, .immediately, .interactively, .never]
        r.record("modes", modes.map { first in modes.map { first == $0 } })
        r.record("modeCount", Set(modes).count)
        let roles: [ScrollAnchorRole] = [.initialOffset, .sizeChanges, .alignment]
        r.record("roles", roles.map { first in roles.map { first == $0 } })
        r.record("roleCount", Set(roles).count)
    }
}
