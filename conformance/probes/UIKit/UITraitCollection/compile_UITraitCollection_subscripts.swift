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
func probe_UIKit_UITraitCollection_compile_UITraitCollection_subscripts(_ r: Recorder) {
    let c = UITraitCollection()
    do { let _: String = c[PlainTrait.self] }
    do { let _: Bool = c[BoolTrait.self] }
    do { let _: Int = c[IntTrait.self] }
    do { let _: Double = c[DoubleTrait.self] }
    do { let _: CGFloat = c[FloatTrait.self] }
    do { let _: Int? = c[OptionalIntTrait.self] }
    do { let _: Double? = c[OptionalDoubleTrait.self] }
    do { let _: CGFloat? = c[OptionalFloatTrait.self] }
    do { let _: IntChoice = c[IntRawTrait.self] }
    do { let _: DoubleChoice = c[DoubleRawTrait.self] }
    do { let _: FloatChoice = c[FloatRawTrait.self] }
    do { let _: TextChoice = c[TextRawTrait.self] }
    r.record("compiled", true)
}
