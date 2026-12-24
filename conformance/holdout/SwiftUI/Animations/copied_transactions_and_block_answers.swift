// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

func probe_SwiftUI_Animations_copied_transactions_and_block_answers(_ r: Recorder) {
    var original = Transaction(animation: .easeOut)
    original.disablesAnimations = true
    var copy = original
    copy.disablesAnimations = false
    r.record("originalStill", original.disablesAnimations)
    r.record("copyChanged", copy.disablesAnimations)
    r.record("animationKept", copy.animation == .easeOut)
    r.record("answer", withTransaction(original) { withAnimation(nil) { "inner" } })
    r.record("optional", withTransaction(\.animation, nil) { Int("12") })
}
