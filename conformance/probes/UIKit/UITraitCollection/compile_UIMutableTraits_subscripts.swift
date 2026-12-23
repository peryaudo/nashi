// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private enum IntChoice: Int { case first = 1, second = 2 }
private enum DoubleChoice: Double { case first = 1, second = 2 }
private enum FloatChoice: CGFloat { case first = 1, second = 2 }
private enum TextChoice: String { case first, second }
private struct PlainTrait: UITraitDefinition { static let defaultValue = "plain" }
private struct BoolTrait: UITraitDefinition { static let defaultValue = false }
private struct IntTrait: UITraitDefinition { static let defaultValue = 3 }
private struct DoubleTrait: UITraitDefinition { static let defaultValue: Double = 0.5 }
private struct FloatTrait: UITraitDefinition { static let defaultValue: CGFloat = 1.5 }
private struct OptionalIntTrait: UITraitDefinition { static let defaultValue: Int? = nil }
private struct OptionalDoubleTrait: UITraitDefinition { static let defaultValue: Double? = nil }
private struct OptionalFloatTrait: UITraitDefinition { static let defaultValue: CGFloat? = nil }
private struct IntRawTrait: UITraitDefinition { static let defaultValue = IntChoice.first }
private struct DoubleRawTrait: UITraitDefinition { static let defaultValue = DoubleChoice.first }
private struct FloatRawTrait: UITraitDefinition { static let defaultValue = FloatChoice.first }
private struct TextRawTrait: UITraitDefinition { static let defaultValue = TextChoice.first }

@MainActor
func probe_UIKit_UITraitCollection_compile_UIMutableTraits_subscripts(_ r: Recorder) {
    let mutations: UITraitCollection.TraitMutations = { traits in
        do { let _: String = traits[PlainTrait.self]; traits[PlainTrait.self] = "x" }
        do { let _: Bool = traits[BoolTrait.self]; traits[BoolTrait.self] = true }
        do { let _: Int = traits[IntTrait.self]; traits[IntTrait.self] = 7 }
        do { let _: Double = traits[DoubleTrait.self]; traits[DoubleTrait.self] = 2.25 }
        do { let _: CGFloat = traits[FloatTrait.self]; traits[FloatTrait.self] = 2.75 }
        do { let _: Int? = traits[OptionalIntTrait.self]; traits[OptionalIntTrait.self] = 4 }
        do { let _: Double? = traits[OptionalDoubleTrait.self]; traits[OptionalDoubleTrait.self] = 4.5 }
        do { let _: CGFloat? = traits[OptionalFloatTrait.self]; traits[OptionalFloatTrait.self] = 5.5 }
        do { let _: IntChoice = traits[IntRawTrait.self]; traits[IntRawTrait.self] = .second }
        do { let _: DoubleChoice = traits[DoubleRawTrait.self]; traits[DoubleRawTrait.self] = .second }
        do { let _: FloatChoice = traits[FloatRawTrait.self]; traits[FloatRawTrait.self] = .second }
        do { let _: TextChoice = traits[TextRawTrait.self]; traits[TextRawTrait.self] = .second }
    }
    _ = mutations
    r.record("compiled", true)
}
