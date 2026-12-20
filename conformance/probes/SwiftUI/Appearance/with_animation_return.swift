// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_Appearance_with_animation_return(_ r: Recorder) {
    var calls = 0
    let a = withAnimation { calls += 1; return 11 }
    let b = withAnimation(nil) { calls += 1; return 22 }
    let c = withAnimation(.linear) { calls += 1; return 33 }
    r.record("results", [a, b, c])
    r.record("calls", calls)
}
