// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_quartz_ribbon_orchard(_ r: Recorder) {
    let base = VariableColorSymbolEffect.variableColor
    r.record("first", base.dimInactiveLayers.hideInactiveLayers == base.hideInactiveLayers)
    r.record("second", base.nonReversing.reversing == base.reversing)
    r.record("third", base.iterative.hideInactiveLayers.reversing == base.reversing.hideInactiveLayers.iterative)
    r.record("fourth", base.iterative.dimInactiveLayers.cumulative == base.cumulative.dimInactiveLayers)
}
