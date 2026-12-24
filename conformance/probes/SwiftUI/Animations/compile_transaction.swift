// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

private func value() throws -> Int { 3 }

@MainActor
func probe_SwiftUI_Animations_compile_transaction(_ r: Recorder) {
    let use = {
        var first = Transaction()
        let second = Transaction(animation: .linear)
        first.animation = second.animation
        first.disablesAnimations = !second.disablesAnimations
        let a: Int = withTransaction(first) { 1 }
        let b: Int = withTransaction(\.animation, nil) { 2 }
        let c: Int = try withTransaction(\.disablesAnimations, true) { try value() }
        return a + b + c
    }
    _ = use
    r.record("compiles", true)
}
