// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_names_visible_through_uikit(_ r: Recorder) {
    let options = SymbolEffectOptions.default
    let effect = BounceSymbolEffect.bounce
    r.record("options", options == SymbolEffectOptions.default)
    r.record("effect", effect == BounceSymbolEffect.bounce)
}
