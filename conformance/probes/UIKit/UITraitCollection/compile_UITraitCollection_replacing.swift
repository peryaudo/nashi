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
func probe_UIKit_UITraitCollection_compile_UITraitCollection_replacing(_ r: Recorder) {
    let c = UITraitCollection()
    let _: UITraitCollection = c.replacing(PlainTrait.self, value: "x")
    let _: UITraitCollection = c.replacing(BoolTrait.self, value: true)
    let _: UITraitCollection = c.replacing(IntTrait.self, value: 7)
    let _: UITraitCollection = c.replacing(DoubleTrait.self, value: 2.25)
    let _: UITraitCollection = c.replacing(FloatTrait.self, value: 2.75)
    let _: UITraitCollection = c.replacing(OptionalIntTrait.self, value: 4)
    let _: UITraitCollection = c.replacing(OptionalDoubleTrait.self, value: 4.5)
    let _: UITraitCollection = c.replacing(OptionalFloatTrait.self, value: 5.5)
    let _: UITraitCollection = c.replacing(IntRawTrait.self, value: .second)
    let _: UITraitCollection = c.replacing(DoubleRawTrait.self, value: .second)
    let _: UITraitCollection = c.replacing(FloatRawTrait.self, value: .second)
    let _: UITraitCollection = c.replacing(TextRawTrait.self, value: .second)
    r.record("compiled", true)
}
