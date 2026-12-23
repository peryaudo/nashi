// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private struct Number: UITraitDefinition { static let defaultValue = 0 }
private struct Flag: UITraitDefinition { static let defaultValue = false }
private struct Word: UITraitDefinition { static let defaultValue = "none" }
private struct Maybe: UITraitDefinition { static let defaultValue: Int? = nil }
private struct Late: UITraitDefinition { static let defaultValue = 0 }

@MainActor
func probe_UIKit_UITraitCollection_custom_trait_merge_of_several_elements(_ r: Recorder) {
    let three = UITraitCollection(traitsFrom: [
        UITraitCollection(Number.self, value: 1),
        UITraitCollection(Number.self, value: 2),
        UITraitCollection(Number.self, value: 3)
    ])
    r.record("three", three[Number.self])
    let late = UITraitCollection(traitsFrom: [
        UITraitCollection(Number.self, value: 4),
        UITraitCollection(Late.self, value: 5)
    ])
    r.record("laterOnly", [late[Number.self], late[Late.self]])
    let flags = UITraitCollection(traitsFrom: [
        UITraitCollection(Flag.self, value: false),
        UITraitCollection(Flag.self, value: true)
    ])
    r.record("flagFalseThenTrue", flags[Flag.self])
    let cleared = UITraitCollection(traitsFrom: [
        UITraitCollection(Flag.self, value: true),
        UITraitCollection(Flag.self, value: false)
    ])
    r.record("flagTrueThenFalse", cleared[Flag.self])
    let words = UITraitCollection(traitsFrom: [
        UITraitCollection(Word.self, value: "first"),
        UITraitCollection(Word.self, value: "second")
    ])
    r.record("words", words[Word.self])
    let maybe = UITraitCollection(traitsFrom: [
        UITraitCollection(Maybe.self, value: 6),
        UITraitCollection(Maybe.self, value: 7)
    ])
    r.record("optional", maybe[Maybe.self] as Any?)
    let nothing = UITraitCollection(traitsFrom: [
        UITraitCollection(Maybe.self, value: 8),
        UITraitCollection(Maybe.self, value: nil)
    ])
    r.record("optionalThenNil", nothing[Maybe.self] as Any?)
}
