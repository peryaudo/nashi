// SPDX-License-Identifier: Apache-2.0

// docs/spec/Symbols/SymbolEffects.md, D5. Declared here because Symbols is built before `Angle`.

internal import NashiRuntime

extension WiggleSymbolEffect {
    public func custom(angle: Angle) -> WiggleSymbolEffect {
        nashiUnimplemented("WiggleSymbolEffect.custom(angle:)")
    }
}
