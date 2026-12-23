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
func probe_UIKit_UITraitCollection_custom_trait_value_types(_ r: Recorder) {
    let c = UITraitCollection()
    r.record("PlainTrait", [c[PlainTrait.self], c.replacing(PlainTrait.self, value: "x")[PlainTrait.self], UITraitCollection(PlainTrait.self, value: "x")[PlainTrait.self]])
    r.record("BoolTrait", [c[BoolTrait.self], c.replacing(BoolTrait.self, value: true)[BoolTrait.self], UITraitCollection(BoolTrait.self, value: true)[BoolTrait.self]])
    r.record("IntTrait", [c[IntTrait.self], c.replacing(IntTrait.self, value: 7)[IntTrait.self], UITraitCollection(IntTrait.self, value: 7)[IntTrait.self]])
    r.record("DoubleTrait", [c[DoubleTrait.self], c.replacing(DoubleTrait.self, value: 2.25)[DoubleTrait.self], UITraitCollection(DoubleTrait.self, value: 2.25)[DoubleTrait.self]])
    r.record("FloatTrait", [c[FloatTrait.self], c.replacing(FloatTrait.self, value: 2.75)[FloatTrait.self], UITraitCollection(FloatTrait.self, value: 2.75)[FloatTrait.self]])
    r.record("OptionalIntTrait", [c[OptionalIntTrait.self] as Any?, c.replacing(OptionalIntTrait.self, value: 4)[OptionalIntTrait.self], UITraitCollection(OptionalIntTrait.self, value: 4)[OptionalIntTrait.self]])
    r.record("OptionalDoubleTrait", [c[OptionalDoubleTrait.self] as Any?, c.replacing(OptionalDoubleTrait.self, value: 4.5)[OptionalDoubleTrait.self], UITraitCollection(OptionalDoubleTrait.self, value: 4.5)[OptionalDoubleTrait.self]])
    r.record("OptionalFloatTrait", [c[OptionalFloatTrait.self] as Any?, c.replacing(OptionalFloatTrait.self, value: 5.5)[OptionalFloatTrait.self], UITraitCollection(OptionalFloatTrait.self, value: 5.5)[OptionalFloatTrait.self]])
    r.record("IntRawTrait", [c[IntRawTrait.self].rawValue, c.replacing(IntRawTrait.self, value: .second)[IntRawTrait.self].rawValue, UITraitCollection(IntRawTrait.self, value: .second)[IntRawTrait.self].rawValue])
    r.record("DoubleRawTrait", [c[DoubleRawTrait.self].rawValue, c.replacing(DoubleRawTrait.self, value: .second)[DoubleRawTrait.self].rawValue, UITraitCollection(DoubleRawTrait.self, value: .second)[DoubleRawTrait.self].rawValue])
    r.record("FloatRawTrait", [c[FloatRawTrait.self].rawValue, c.replacing(FloatRawTrait.self, value: .second)[FloatRawTrait.self].rawValue, UITraitCollection(FloatRawTrait.self, value: .second)[FloatRawTrait.self].rawValue])
    r.record("TextRawTrait", [c[TextRawTrait.self].rawValue, c.replacing(TextRawTrait.self, value: .second)[TextRawTrait.self].rawValue, UITraitCollection(TextRawTrait.self, value: .second)[TextRawTrait.self].rawValue])
}
