// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_WiggleSymbolEffect_custom_angle_Angle(_ r: Recorder) {
    let _: (WiggleSymbolEffect, Angle) -> WiggleSymbolEffect = { $0.custom(angle: $1) }
    r.record("compiled", true)
}
