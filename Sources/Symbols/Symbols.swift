// SPDX-License-Identifier: Apache-2.0

// docs/spec/Symbols/SymbolEffects.md, "Values". An effect holds the choice made of each kind of
// modifier, nil where none was made.

public protocol SymbolEffect: Hashable, Sendable {
    var configuration: SymbolEffectConfiguration { get }
}

public protocol DiscreteSymbolEffect {}

public protocol IndefiniteSymbolEffect {}

public protocol ContentTransitionSymbolEffect {}

public protocol TransitionSymbolEffect {}

extension SymbolEffect {
    fileprivate func setting<Value>(_ choice: WritableKeyPath<Self, Value>, _ value: Value) -> Self {
        var effect = self
        effect[keyPath: choice] = value
        return effect
    }
}

enum SymbolEffectScope: Hashable, Sendable {
    case byLayer, wholeSymbol, individually
}

enum SymbolEffectVerticalDirection: Hashable, Sendable {
    case up, down
}

extension SymbolEffect where Self == AppearSymbolEffect {
    public static var appear: AppearSymbolEffect { AppearSymbolEffect() }
}

extension SymbolEffect where Self == AutomaticSymbolEffect {
    public static var automatic: AutomaticSymbolEffect { AutomaticSymbolEffect() }
}

extension SymbolEffect where Self == BounceSymbolEffect {
    public static var bounce: BounceSymbolEffect { BounceSymbolEffect() }
}

extension SymbolEffect where Self == BreatheSymbolEffect {
    public static var breathe: BreatheSymbolEffect { BreatheSymbolEffect() }
}

extension SymbolEffect where Self == DisappearSymbolEffect {
    public static var disappear: DisappearSymbolEffect { DisappearSymbolEffect() }
}

extension SymbolEffect where Self == DrawOffSymbolEffect {
    public static var drawOff: DrawOffSymbolEffect { DrawOffSymbolEffect() }
}

extension SymbolEffect where Self == DrawOnSymbolEffect {
    public static var drawOn: DrawOnSymbolEffect { DrawOnSymbolEffect() }
}

extension SymbolEffect where Self == PulseSymbolEffect {
    public static var pulse: PulseSymbolEffect { PulseSymbolEffect() }
}

extension SymbolEffect where Self == ReplaceSymbolEffect {
    public static var replace: ReplaceSymbolEffect { ReplaceSymbolEffect() }
}

extension SymbolEffect where Self == RotateSymbolEffect {
    public static var rotate: RotateSymbolEffect { RotateSymbolEffect() }
}

extension SymbolEffect where Self == ScaleSymbolEffect {
    public static var scale: ScaleSymbolEffect { ScaleSymbolEffect() }
}

extension SymbolEffect where Self == VariableColorSymbolEffect {
    public static var variableColor: VariableColorSymbolEffect { VariableColorSymbolEffect() }
}

extension SymbolEffect where Self == WiggleSymbolEffect {
    public static var wiggle: WiggleSymbolEffect { WiggleSymbolEffect() }
}

public struct SymbolEffectConfiguration: Hashable, Sendable {
    fileprivate let effect: ErasedSymbolEffect

    fileprivate init(effect: any SymbolEffect) {
        self.effect = ErasedSymbolEffect(value: effect)
    }
}

private struct ErasedSymbolEffect: Hashable, Sendable {
    let value: any SymbolEffect

    static func == (lhs: ErasedSymbolEffect, rhs: ErasedSymbolEffect) -> Bool {
        AnyHashable(lhs.value) == AnyHashable(rhs.value)
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(AnyHashable(value))
    }
}

public struct SymbolEffectOptions: Hashable, Sendable {
    public struct RepeatBehavior {
        fileprivate let repetition: Repetition

        public static var continuous: SymbolEffectOptions.RepeatBehavior { .init(repetition: .continuous) }
        public static var periodic: SymbolEffectOptions.RepeatBehavior { periodic() }
        public static func periodic(_ count: Int? = nil, delay: Double? = nil) -> SymbolEffectOptions.RepeatBehavior {
            .init(repetition: .periodic(count: count, delay: delay))
        }
    }

    fileprivate enum Repetition: Hashable, Sendable {
        case continuous
        case periodic(count: Int?, delay: Double?)
    }

    private var repetition: Repetition?
    private var rate = 1.0

    private func repeating(as repetition: Repetition?) -> SymbolEffectOptions {
        var options = self
        options.repetition = repetition
        return options
    }

    public static var `default`: SymbolEffectOptions { SymbolEffectOptions() }
    public var nonRepeating: SymbolEffectOptions { `repeat`(1) }
    public static var nonRepeating: SymbolEffectOptions { `default`.nonRepeating }
    public func `repeat`(_ count: Int?) -> SymbolEffectOptions {
        repeating(as: count.map { .periodic(count: $0, delay: nil) })
    }
    public func `repeat`(_ behavior: SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions {
        repeating(as: behavior.repetition)
    }
    public static func `repeat`(_ count: Int?) -> SymbolEffectOptions {
        `default`.`repeat`(count)
    }
    public static func `repeat`(_ behavior: SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions {
        `default`.`repeat`(behavior)
    }
    public var repeating: SymbolEffectOptions { `repeat`(.periodic) }
    public static var repeating: SymbolEffectOptions { `default`.repeating }
    public func speed(_ speed: Double) -> SymbolEffectOptions {
        var options = self
        options.rate = speed
        return options
    }
    public static func speed(_ speed: Double) -> SymbolEffectOptions {
        `default`.speed(speed)
    }
}

public struct AutomaticSymbolEffect: SymbolEffect, ContentTransitionSymbolEffect, TransitionSymbolEffect {
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
}

public struct BounceSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    private var direction: SymbolEffectVerticalDirection?
    private var scope: SymbolEffectScope?

    public var byLayer: BounceSymbolEffect { setting(\.scope, .byLayer) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var down: BounceSymbolEffect { setting(\.direction, .down) }
    public var up: BounceSymbolEffect { setting(\.direction, .up) }
    public var wholeSymbol: BounceSymbolEffect { setting(\.scope, .wholeSymbol) }
}

public struct PulseSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    private var scope: SymbolEffectScope?

    public var byLayer: PulseSymbolEffect { setting(\.scope, .byLayer) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var wholeSymbol: PulseSymbolEffect { setting(\.scope, .wholeSymbol) }
}

public struct VariableColorSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    private enum Style: Hashable, Sendable { case cumulative, iterative }
    private enum InactiveLayers: Hashable, Sendable { case hidden, dimmed }

    private var style: Style?
    private var isReversing: Bool?
    private var inactiveLayers: InactiveLayers?

    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var cumulative: VariableColorSymbolEffect { setting(\.style, .cumulative) }
    public var dimInactiveLayers: VariableColorSymbolEffect { setting(\.inactiveLayers, .dimmed) }
    public var hideInactiveLayers: VariableColorSymbolEffect { setting(\.inactiveLayers, .hidden) }
    public var iterative: VariableColorSymbolEffect { setting(\.style, .iterative) }
    public var nonReversing: VariableColorSymbolEffect { setting(\.isReversing, false) }
    public var reversing: VariableColorSymbolEffect { setting(\.isReversing, true) }
}

public struct ScaleSymbolEffect: SymbolEffect, IndefiniteSymbolEffect {
    private var direction: SymbolEffectVerticalDirection?
    private var scope: SymbolEffectScope?

    public var byLayer: ScaleSymbolEffect { setting(\.scope, .byLayer) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var down: ScaleSymbolEffect { setting(\.direction, .down) }
    public var up: ScaleSymbolEffect { setting(\.direction, .up) }
    public var wholeSymbol: ScaleSymbolEffect { setting(\.scope, .wholeSymbol) }
}

public struct AppearSymbolEffect: SymbolEffect, IndefiniteSymbolEffect, TransitionSymbolEffect {
    private var direction: SymbolEffectVerticalDirection?
    private var scope: SymbolEffectScope?

    public var byLayer: AppearSymbolEffect { setting(\.scope, .byLayer) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var down: AppearSymbolEffect { setting(\.direction, .down) }
    public var up: AppearSymbolEffect { setting(\.direction, .up) }
    public var wholeSymbol: AppearSymbolEffect { setting(\.scope, .wholeSymbol) }
}

public struct DisappearSymbolEffect: SymbolEffect, IndefiniteSymbolEffect, TransitionSymbolEffect {
    private var direction: SymbolEffectVerticalDirection?
    private var scope: SymbolEffectScope?

    public var byLayer: DisappearSymbolEffect { setting(\.scope, .byLayer) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var down: DisappearSymbolEffect { setting(\.direction, .down) }
    public var up: DisappearSymbolEffect { setting(\.direction, .up) }
    public var wholeSymbol: DisappearSymbolEffect { setting(\.scope, .wholeSymbol) }
}

public struct ReplaceSymbolEffect: SymbolEffect, ContentTransitionSymbolEffect {
    private enum Direction: Hashable, Sendable { case downUp, offUp, upUp }

    private var direction: Direction?
    private var scope: SymbolEffectScope?

    public struct MagicReplace: SymbolEffect, ContentTransitionSymbolEffect {
        fileprivate let fallback: ReplaceSymbolEffect

        public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    }

    public var byLayer: ReplaceSymbolEffect { setting(\.scope, .byLayer) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var downUp: ReplaceSymbolEffect { setting(\.direction, .downUp) }
    public static var downUp: ReplaceSymbolEffect { ReplaceSymbolEffect().downUp }
    public func magic(fallback: ReplaceSymbolEffect) -> ReplaceSymbolEffect.MagicReplace {
        MagicReplace(fallback: fallback)
    }
    public var offUp: ReplaceSymbolEffect { setting(\.direction, .offUp) }
    public static var offUp: ReplaceSymbolEffect { ReplaceSymbolEffect().offUp }
    public var upUp: ReplaceSymbolEffect { setting(\.direction, .upUp) }
    public static var upUp: ReplaceSymbolEffect { ReplaceSymbolEffect().upUp }
    public var wholeSymbol: ReplaceSymbolEffect { setting(\.scope, .wholeSymbol) }
}

public struct BreatheSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    private enum Style: Hashable, Sendable { case plain, pulse }

    private var style: Style?
    private var scope: SymbolEffectScope?

    public var byLayer: BreatheSymbolEffect { setting(\.scope, .byLayer) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var plain: BreatheSymbolEffect { setting(\.style, .plain) }
    public var pulse: BreatheSymbolEffect { setting(\.style, .pulse) }
    public var wholeSymbol: BreatheSymbolEffect { setting(\.scope, .wholeSymbol) }
}

public struct RotateSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    private var isClockwise: Bool?
    private var scope: SymbolEffectScope?

    public var byLayer: RotateSymbolEffect { setting(\.scope, .byLayer) }
    public var clockwise: RotateSymbolEffect { setting(\.isClockwise, true) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var counterClockwise: RotateSymbolEffect { setting(\.isClockwise, false) }
    public var wholeSymbol: RotateSymbolEffect { setting(\.scope, .wholeSymbol) }
}

public struct WiggleSymbolEffect: SymbolEffect, DiscreteSymbolEffect, IndefiniteSymbolEffect {
    private enum Direction: Hashable, Sendable {
        case clockwise, counterClockwise, forward, backward
        case degrees(Double)
    }

    private var direction: Direction?
    private var scope: SymbolEffectScope?

    public var backward: WiggleSymbolEffect { setting(\.direction, .backward) }
    public var byLayer: WiggleSymbolEffect { setting(\.scope, .byLayer) }
    public var clockwise: WiggleSymbolEffect { setting(\.direction, .clockwise) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var counterClockwise: WiggleSymbolEffect { setting(\.direction, .counterClockwise) }
    public func custom(angle: Double) -> WiggleSymbolEffect {
        setting(\.direction, .degrees(angle))
    }
    public var down: WiggleSymbolEffect { setting(\.direction, .degrees(90)) }
    public var forward: WiggleSymbolEffect { setting(\.direction, .forward) }
    public var left: WiggleSymbolEffect { setting(\.direction, .degrees(180)) }
    public var right: WiggleSymbolEffect { setting(\.direction, .degrees(0)) }
    public var up: WiggleSymbolEffect { setting(\.direction, .degrees(-90)) }
    public var wholeSymbol: WiggleSymbolEffect { setting(\.scope, .wholeSymbol) }
}

public struct DrawOnSymbolEffect: SymbolEffect, IndefiniteSymbolEffect, TransitionSymbolEffect {
    private var scope: SymbolEffectScope?

    public var byLayer: DrawOnSymbolEffect { setting(\.scope, .byLayer) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var individually: DrawOnSymbolEffect { setting(\.scope, .individually) }
    public var wholeSymbol: DrawOnSymbolEffect { setting(\.scope, .wholeSymbol) }
}

public struct DrawOffSymbolEffect: SymbolEffect, IndefiniteSymbolEffect, TransitionSymbolEffect {
    private var isReversed: Bool?
    private var scope: SymbolEffectScope?

    public var byLayer: DrawOffSymbolEffect { setting(\.scope, .byLayer) }
    public var configuration: SymbolEffectConfiguration { SymbolEffectConfiguration(effect: self) }
    public var individually: DrawOffSymbolEffect { setting(\.scope, .individually) }
    public var nonReversed: DrawOffSymbolEffect { setting(\.isReversed, false) }
    public var reversed: DrawOffSymbolEffect { setting(\.isReversed, true) }
    public var wholeSymbol: DrawOffSymbolEffect { setting(\.scope, .wholeSymbol) }
}
