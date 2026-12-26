// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_effect_classes_by_cast(_ r: Recorder) {
    // The four classes are marker protocols, so the compiler's overload choice tells them apart.
    func effect<T: SymbolEffect>(_: T) -> Bool { return true }
    func effect<T>(_: T) -> Bool { return false }
    func discrete<T: DiscreteSymbolEffect>(_: T) -> Bool { return true }
    func discrete<T>(_: T) -> Bool { return false }
    func indefinite<T: IndefiniteSymbolEffect>(_: T) -> Bool { return true }
    func indefinite<T>(_: T) -> Bool { return false }
    func content<T: ContentTransitionSymbolEffect>(_: T) -> Bool { return true }
    func content<T>(_: T) -> Bool { return false }
    func transition<T: TransitionSymbolEffect>(_: T) -> Bool { return true }
    func transition<T>(_: T) -> Bool { return false }
    let automaticValue = AutomaticSymbolEffect.automatic
    r.record("automatic", [effect(automaticValue), discrete(automaticValue), indefinite(automaticValue), content(automaticValue), transition(automaticValue)])
    let bounceValue = BounceSymbolEffect.bounce
    r.record("bounce", [effect(bounceValue), discrete(bounceValue), indefinite(bounceValue), content(bounceValue), transition(bounceValue)])
    let pulseValue = PulseSymbolEffect.pulse
    r.record("pulse", [effect(pulseValue), discrete(pulseValue), indefinite(pulseValue), content(pulseValue), transition(pulseValue)])
    let variableColorValue = VariableColorSymbolEffect.variableColor
    r.record("variableColor", [effect(variableColorValue), discrete(variableColorValue), indefinite(variableColorValue), content(variableColorValue), transition(variableColorValue)])
    let scaleValue = ScaleSymbolEffect.scale
    r.record("scale", [effect(scaleValue), discrete(scaleValue), indefinite(scaleValue), content(scaleValue), transition(scaleValue)])
    let appearValue = AppearSymbolEffect.appear
    r.record("appear", [effect(appearValue), discrete(appearValue), indefinite(appearValue), content(appearValue), transition(appearValue)])
    let disappearValue = DisappearSymbolEffect.disappear
    r.record("disappear", [effect(disappearValue), discrete(disappearValue), indefinite(disappearValue), content(disappearValue), transition(disappearValue)])
    let replaceValue = ReplaceSymbolEffect.replace
    r.record("replace", [effect(replaceValue), discrete(replaceValue), indefinite(replaceValue), content(replaceValue), transition(replaceValue)])
    let magicValue = ReplaceSymbolEffect.replace.magic(fallback: ReplaceSymbolEffect.replace)
    r.record("magic", [effect(magicValue), discrete(magicValue), indefinite(magicValue), content(magicValue), transition(magicValue)])
    let breatheValue = BreatheSymbolEffect.breathe
    r.record("breathe", [effect(breatheValue), discrete(breatheValue), indefinite(breatheValue), content(breatheValue), transition(breatheValue)])
    let rotateValue = RotateSymbolEffect.rotate
    r.record("rotate", [effect(rotateValue), discrete(rotateValue), indefinite(rotateValue), content(rotateValue), transition(rotateValue)])
    let wiggleValue = WiggleSymbolEffect.wiggle
    r.record("wiggle", [effect(wiggleValue), discrete(wiggleValue), indefinite(wiggleValue), content(wiggleValue), transition(wiggleValue)])
    let drawOnValue = DrawOnSymbolEffect.drawOn
    r.record("drawOn", [effect(drawOnValue), discrete(drawOnValue), indefinite(drawOnValue), content(drawOnValue), transition(drawOnValue)])
    let drawOffValue = DrawOffSymbolEffect.drawOff
    r.record("drawOff", [effect(drawOffValue), discrete(drawOffValue), indefinite(drawOffValue), content(drawOffValue), transition(drawOffValue)])
    let optionsValue = SymbolEffectOptions.default
    r.record("options", [effect(optionsValue), discrete(optionsValue), indefinite(optionsValue), content(optionsValue), transition(optionsValue)])
}
