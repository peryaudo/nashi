// SPDX-License-Identifier: Apache-2.0

// docs/spec/Symbols/SymbolEffects.md.

internal import NashiRuntime

public protocol SymbolEffect: Hashable, Sendable {
    var configuration: SymbolEffectConfiguration { get }
}

public protocol DiscreteSymbolEffect {}

public protocol IndefiniteSymbolEffect {}

public protocol ContentTransitionSymbolEffect {}

public protocol TransitionSymbolEffect {}

extension SymbolEffect where Self == AppearSymbolEffect {
    public static var appear: AppearSymbolEffect { nashiUnimplemented("SymbolEffect.appear") }
}

extension SymbolEffect where Self == AutomaticSymbolEffect {
    public static var automatic: AutomaticSymbolEffect { nashiUnimplemented("SymbolEffect.automatic") }
}

extension SymbolEffect where Self == BounceSymbolEffect {
    public static var bounce: BounceSymbolEffect { nashiUnimplemented("SymbolEffect.bounce") }
}

extension SymbolEffect where Self == BreatheSymbolEffect {
    public static var breathe: BreatheSymbolEffect { nashiUnimplemented("SymbolEffect.breathe") }
}

extension SymbolEffect where Self == DisappearSymbolEffect {
    public static var disappear: DisappearSymbolEffect { nashiUnimplemented("SymbolEffect.disappear") }
}

extension SymbolEffect where Self == DrawOffSymbolEffect {
    public static var drawOff: DrawOffSymbolEffect { nashiUnimplemented("SymbolEffect.drawOff") }
}

extension SymbolEffect where Self == DrawOnSymbolEffect {
    public static var drawOn: DrawOnSymbolEffect { nashiUnimplemented("SymbolEffect.drawOn") }
}

extension SymbolEffect where Self == PulseSymbolEffect {
    public static var pulse: PulseSymbolEffect { nashiUnimplemented("SymbolEffect.pulse") }
}

extension SymbolEffect where Self == ReplaceSymbolEffect {
    public static var replace: ReplaceSymbolEffect { nashiUnimplemented("SymbolEffect.replace") }
}

extension SymbolEffect where Self == RotateSymbolEffect {
    public static var rotate: RotateSymbolEffect { nashiUnimplemented("SymbolEffect.rotate") }
}

extension SymbolEffect where Self == ScaleSymbolEffect {
    public static var scale: ScaleSymbolEffect { nashiUnimplemented("SymbolEffect.scale") }
}

extension SymbolEffect where Self == VariableColorSymbolEffect {
    public static var variableColor: VariableColorSymbolEffect { nashiUnimplemented("SymbolEffect.variableColor") }
}

extension SymbolEffect where Self == WiggleSymbolEffect {
    public static var wiggle: WiggleSymbolEffect { nashiUnimplemented("SymbolEffect.wiggle") }
}

public struct SymbolEffectConfiguration: Hashable, Sendable {}

public struct SymbolEffectOptions: Hashable, Sendable {
    public struct RepeatBehavior {
        public static var continuous: SymbolEffectOptions.RepeatBehavior { nashiUnimplemented("SymbolEffectOptions.RepeatBehavior.continuous") }
        public static var periodic: SymbolEffectOptions.RepeatBehavior { nashiUnimplemented("SymbolEffectOptions.RepeatBehavior.periodic") }
        public static func periodic(_ count: Int? = nil, delay: Double? = nil) -> SymbolEffectOptions.RepeatBehavior {
            nashiUnimplemented("SymbolEffectOptions.RepeatBehavior.periodic(_:delay:)")
        }
    }

    public static var `default`: SymbolEffectOptions { nashiUnimplemented("SymbolEffectOptions.default") }
    public var nonRepeating: SymbolEffectOptions { nashiUnimplemented("SymbolEffectOptions.nonRepeating") }
    public static var nonRepeating: SymbolEffectOptions { nashiUnimplemented("SymbolEffectOptions.nonRepeating") }
    public func `repeat`(_ count: Int?) -> SymbolEffectOptions {
        nashiUnimplemented("SymbolEffectOptions.repeat(_:)")
    }
    public func `repeat`(_ behavior: SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions {
        nashiUnimplemented("SymbolEffectOptions.repeat(_:)")
    }
    public static func `repeat`(_ count: Int?) -> SymbolEffectOptions {
        nashiUnimplemented("SymbolEffectOptions.repeat(_:)")
    }
    public static func `repeat`(_ behavior: SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions {
        nashiUnimplemented("SymbolEffectOptions.repeat(_:)")
    }
    public var repeating: SymbolEffectOptions { nashiUnimplemented("SymbolEffectOptions.repeating") }
    public static var repeating: SymbolEffectOptions { nashiUnimplemented("SymbolEffectOptions.repeating") }
    public func speed(_ speed: Double) -> SymbolEffectOptions {
        nashiUnimplemented("SymbolEffectOptions.speed(_:)")
    }
    public static func speed(_ speed: Double) -> SymbolEffectOptions {
        nashiUnimplemented("SymbolEffectOptions.speed(_:)")
    }
}

public struct AutomaticSymbolEffect: SymbolEffect, ContentTransitionSymbolEffect, TransitionSymbolEffect {
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("AutomaticSymbolEffect.configuration") }
}

public struct BounceSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    public var byLayer: BounceSymbolEffect { nashiUnimplemented("BounceSymbolEffect.byLayer") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("BounceSymbolEffect.configuration") }
    public var down: BounceSymbolEffect { nashiUnimplemented("BounceSymbolEffect.down") }
    public var up: BounceSymbolEffect { nashiUnimplemented("BounceSymbolEffect.up") }
    public var wholeSymbol: BounceSymbolEffect { nashiUnimplemented("BounceSymbolEffect.wholeSymbol") }
}

public struct PulseSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    public var byLayer: PulseSymbolEffect { nashiUnimplemented("PulseSymbolEffect.byLayer") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("PulseSymbolEffect.configuration") }
    public var wholeSymbol: PulseSymbolEffect { nashiUnimplemented("PulseSymbolEffect.wholeSymbol") }
}

public struct VariableColorSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("VariableColorSymbolEffect.configuration") }
    public var cumulative: VariableColorSymbolEffect { nashiUnimplemented("VariableColorSymbolEffect.cumulative") }
    public var dimInactiveLayers: VariableColorSymbolEffect { nashiUnimplemented("VariableColorSymbolEffect.dimInactiveLayers") }
    public var hideInactiveLayers: VariableColorSymbolEffect { nashiUnimplemented("VariableColorSymbolEffect.hideInactiveLayers") }
    public var iterative: VariableColorSymbolEffect { nashiUnimplemented("VariableColorSymbolEffect.iterative") }
    public var nonReversing: VariableColorSymbolEffect { nashiUnimplemented("VariableColorSymbolEffect.nonReversing") }
    public var reversing: VariableColorSymbolEffect { nashiUnimplemented("VariableColorSymbolEffect.reversing") }
}

public struct ScaleSymbolEffect: SymbolEffect, IndefiniteSymbolEffect {
    public var byLayer: ScaleSymbolEffect { nashiUnimplemented("ScaleSymbolEffect.byLayer") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("ScaleSymbolEffect.configuration") }
    public var down: ScaleSymbolEffect { nashiUnimplemented("ScaleSymbolEffect.down") }
    public var up: ScaleSymbolEffect { nashiUnimplemented("ScaleSymbolEffect.up") }
    public var wholeSymbol: ScaleSymbolEffect { nashiUnimplemented("ScaleSymbolEffect.wholeSymbol") }
}

public struct AppearSymbolEffect: SymbolEffect, IndefiniteSymbolEffect, TransitionSymbolEffect {
    public var byLayer: AppearSymbolEffect { nashiUnimplemented("AppearSymbolEffect.byLayer") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("AppearSymbolEffect.configuration") }
    public var down: AppearSymbolEffect { nashiUnimplemented("AppearSymbolEffect.down") }
    public var up: AppearSymbolEffect { nashiUnimplemented("AppearSymbolEffect.up") }
    public var wholeSymbol: AppearSymbolEffect { nashiUnimplemented("AppearSymbolEffect.wholeSymbol") }
}

public struct DisappearSymbolEffect: SymbolEffect, IndefiniteSymbolEffect, TransitionSymbolEffect {
    public var byLayer: DisappearSymbolEffect { nashiUnimplemented("DisappearSymbolEffect.byLayer") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("DisappearSymbolEffect.configuration") }
    public var down: DisappearSymbolEffect { nashiUnimplemented("DisappearSymbolEffect.down") }
    public var up: DisappearSymbolEffect { nashiUnimplemented("DisappearSymbolEffect.up") }
    public var wholeSymbol: DisappearSymbolEffect { nashiUnimplemented("DisappearSymbolEffect.wholeSymbol") }
}

public struct ReplaceSymbolEffect: SymbolEffect, ContentTransitionSymbolEffect {
    public struct MagicReplace: SymbolEffect, ContentTransitionSymbolEffect {
        public var configuration: SymbolEffectConfiguration { nashiUnimplemented("ReplaceSymbolEffect.MagicReplace.configuration") }
    }

    public var byLayer: ReplaceSymbolEffect { nashiUnimplemented("ReplaceSymbolEffect.byLayer") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("ReplaceSymbolEffect.configuration") }
    public var downUp: ReplaceSymbolEffect { nashiUnimplemented("ReplaceSymbolEffect.downUp") }
    public static var downUp: ReplaceSymbolEffect { nashiUnimplemented("ReplaceSymbolEffect.downUp") }
    public func magic(fallback: ReplaceSymbolEffect) -> ReplaceSymbolEffect.MagicReplace {
        nashiUnimplemented("ReplaceSymbolEffect.magic(fallback:)")
    }
    public var offUp: ReplaceSymbolEffect { nashiUnimplemented("ReplaceSymbolEffect.offUp") }
    public static var offUp: ReplaceSymbolEffect { nashiUnimplemented("ReplaceSymbolEffect.offUp") }
    public var upUp: ReplaceSymbolEffect { nashiUnimplemented("ReplaceSymbolEffect.upUp") }
    public static var upUp: ReplaceSymbolEffect { nashiUnimplemented("ReplaceSymbolEffect.upUp") }
    public var wholeSymbol: ReplaceSymbolEffect { nashiUnimplemented("ReplaceSymbolEffect.wholeSymbol") }
}

public struct BreatheSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    public var byLayer: BreatheSymbolEffect { nashiUnimplemented("BreatheSymbolEffect.byLayer") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("BreatheSymbolEffect.configuration") }
    public var plain: BreatheSymbolEffect { nashiUnimplemented("BreatheSymbolEffect.plain") }
    public var pulse: BreatheSymbolEffect { nashiUnimplemented("BreatheSymbolEffect.pulse") }
    public var wholeSymbol: BreatheSymbolEffect { nashiUnimplemented("BreatheSymbolEffect.wholeSymbol") }
}

public struct RotateSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    public var byLayer: RotateSymbolEffect { nashiUnimplemented("RotateSymbolEffect.byLayer") }
    public var clockwise: RotateSymbolEffect { nashiUnimplemented("RotateSymbolEffect.clockwise") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("RotateSymbolEffect.configuration") }
    public var counterClockwise: RotateSymbolEffect { nashiUnimplemented("RotateSymbolEffect.counterClockwise") }
    public var wholeSymbol: RotateSymbolEffect { nashiUnimplemented("RotateSymbolEffect.wholeSymbol") }
}

public struct WiggleSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    public var backward: WiggleSymbolEffect { nashiUnimplemented("WiggleSymbolEffect.backward") }
    public var byLayer: WiggleSymbolEffect { nashiUnimplemented("WiggleSymbolEffect.byLayer") }
    public var clockwise: WiggleSymbolEffect { nashiUnimplemented("WiggleSymbolEffect.clockwise") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("WiggleSymbolEffect.configuration") }
    public var counterClockwise: WiggleSymbolEffect { nashiUnimplemented("WiggleSymbolEffect.counterClockwise") }
    public func custom(angle: Double) -> WiggleSymbolEffect {
        nashiUnimplemented("WiggleSymbolEffect.custom(angle:)")
    }
    public var down: WiggleSymbolEffect { nashiUnimplemented("WiggleSymbolEffect.down") }
    public var forward: WiggleSymbolEffect { nashiUnimplemented("WiggleSymbolEffect.forward") }
    public var left: WiggleSymbolEffect { nashiUnimplemented("WiggleSymbolEffect.left") }
    public var right: WiggleSymbolEffect { nashiUnimplemented("WiggleSymbolEffect.right") }
    public var up: WiggleSymbolEffect { nashiUnimplemented("WiggleSymbolEffect.up") }
    public var wholeSymbol: WiggleSymbolEffect { nashiUnimplemented("WiggleSymbolEffect.wholeSymbol") }
}

public struct DrawOnSymbolEffect: SymbolEffect, IndefiniteSymbolEffect, TransitionSymbolEffect {
    public var byLayer: DrawOnSymbolEffect { nashiUnimplemented("DrawOnSymbolEffect.byLayer") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("DrawOnSymbolEffect.configuration") }
    public var individually: DrawOnSymbolEffect { nashiUnimplemented("DrawOnSymbolEffect.individually") }
    public var wholeSymbol: DrawOnSymbolEffect { nashiUnimplemented("DrawOnSymbolEffect.wholeSymbol") }
}

public struct DrawOffSymbolEffect: SymbolEffect, IndefiniteSymbolEffect, TransitionSymbolEffect {
    public var byLayer: DrawOffSymbolEffect { nashiUnimplemented("DrawOffSymbolEffect.byLayer") }
    public var configuration: SymbolEffectConfiguration { nashiUnimplemented("DrawOffSymbolEffect.configuration") }
    public var individually: DrawOffSymbolEffect { nashiUnimplemented("DrawOffSymbolEffect.individually") }
    public var nonReversed: DrawOffSymbolEffect { nashiUnimplemented("DrawOffSymbolEffect.nonReversed") }
    public var reversed: DrawOffSymbolEffect { nashiUnimplemented("DrawOffSymbolEffect.reversed") }
    public var wholeSymbol: DrawOffSymbolEffect { nashiUnimplemented("DrawOffSymbolEffect.wholeSymbol") }
}
