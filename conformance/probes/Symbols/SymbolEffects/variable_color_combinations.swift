// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_variable_color_combinations(_ r: Recorder) {
    let base = VariableColorSymbolEffect.variableColor
    r.record("cumulativeDefault", base == base.cumulative)
    r.record("iterativeDefault", base == base.iterative)
    r.record("reversingDefault", base == base.reversing)
    r.record("nonReversingDefault", base == base.nonReversing)
    r.record("hideDefault", base == base.hideInactiveLayers)
    r.record("dimDefault", base == base.dimInactiveLayers)
    r.record("iterativeThenCumulative", base.iterative.cumulative == base.cumulative)
    r.record("cumulativeThenIterative", base.cumulative.iterative == base.iterative)
    r.record("reversingThenNot", base.reversing.nonReversing == base.nonReversing)
    r.record("hideThenDim", base.hideInactiveLayers.dimInactiveLayers == base.dimInactiveLayers)
    r.record("reversingKeptAfterStyle", base.reversing.cumulative.iterative == base.iterative.reversing)
    r.record("hideKeptAfterStyle", base.hideInactiveLayers.iterative.cumulative == base.cumulative.hideInactiveLayers)
    r.record("reversingAndDimOrders", base.reversing.dimInactiveLayers == base.dimInactiveLayers.reversing)
    r.record("cumulativeAndReversingDiffers", base.cumulative.reversing == base.cumulative)
}
