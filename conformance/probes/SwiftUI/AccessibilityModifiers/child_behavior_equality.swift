// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_child_behavior_equality(_ r: Recorder) {
    let behaviors: [AccessibilityChildBehavior] = [.ignore, .combine, .contain]
    r.record("equal", behaviors.map { a in behaviors.map { a == $0 } })
    r.record("hashAgrees", behaviors.map { a in behaviors.map { a.hashValue == $0.hashValue && a == $0 } })
    r.record("setCount", Set(behaviors + [.ignore, .combine]).count)
}
