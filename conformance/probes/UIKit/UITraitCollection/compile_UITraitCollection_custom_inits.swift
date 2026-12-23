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
func probe_UIKit_UITraitCollection_compile_UITraitCollection_custom_inits(_ r: Recorder) {
    _ = UITraitCollection(PlainTrait.self, value: "x")
    _ = UITraitCollection(BoolTrait.self, value: true)
    _ = UITraitCollection(IntTrait.self, value: 7)
    _ = UITraitCollection(DoubleTrait.self, value: 2.25)
    _ = UITraitCollection(FloatTrait.self, value: 2.75)
    _ = UITraitCollection(OptionalIntTrait.self, value: 4)
    _ = UITraitCollection(OptionalDoubleTrait.self, value: 4.5)
    _ = UITraitCollection(OptionalFloatTrait.self, value: 5.5)
    _ = UITraitCollection(IntRawTrait.self, value: .second)
    _ = UITraitCollection(DoubleRawTrait.self, value: .second)
    _ = UITraitCollection(FloatRawTrait.self, value: .second)
    _ = UITraitCollection(TextRawTrait.self, value: .second)
    r.record("compiled", true)
}
