// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import UIKit
internal import NashiRuntime

// The elements a hosting view lists for an accessibility client. The rules and the recording they come
// from: docs/spec/SwiftUI/AccessibilityModifiers.md, "Under an accessibility client".

internal struct HostedElement {
    enum Kind { case text, image, shape, button, toggle, slider, group, list }
    var kind: Kind
    var frame: CGRect
    var label: String?
    var value: String?
    var traits: UIAccessibilityTraits = .none
    // A shape is an element only once a modifier reaches it.
    var latent = false
    var hidden = false
    var modal = false
    var disabled = false
    // A slider is its own element, so writes go to the view.
    var view: UIView?

    var isListed: Bool { !latent && !hidden }
}

@MainActor internal final class AccessibilityElements {
    private var elements: [HostedElement] = []
    private var active = false
    private var modified = false
    // Whether a write changes what a tree holds; neither a hint nor an identifier does.
    private var changed = false
    // Content whose elements are not known. It matters only where a write changes the list.
    private var unknown: String?
    // A list's rows list their elements on their own cells.
    private var rows: [(view: UIView, elements: [HostedElement])] = []

    func begin(active: Bool) {
        self.active = active
        elements.removeAll()
        modified = false
        changed = false
        unknown = nil
        rows.removeAll()
    }

    private var collecting: Bool { active && !HiddenLayout.active }

    func unsupported(_ content: String) {
        if collecting { unknown = content }
    }

    private func add(_ element: HostedElement) {
        if collecting { elements.append(element) }
    }

    func text(_ content: String, enabled: Bool, in rect: CGRect) {
        add(HostedElement(kind: .text, frame: rect, label: content, traits: .staticText, latent: content.isEmpty,
                          disabled: !enabled))
    }

    func shape(in rect: CGRect) {
        add(HostedElement(kind: .shape, frame: rect, latent: true))
    }

    // An image made from a `UIImage` has no label of its own.
    func image(in rect: CGRect) {
        add(HostedElement(kind: .image, frame: rect, traits: .image))
    }

    func list(in rect: CGRect) {
        add(HostedElement(kind: .list, frame: rect))
    }

    /// Draws a row of a list into the content view of its cell. A row of one text takes the cell's frame.
    func row(_ view: UIView, isHeader: Bool, _ draw: () -> Preferences) -> Preferences {
        let start = elements.count
        let preferences = draw()
        guard collecting else { return preferences }
        var made = Array(elements[start...])
        elements.removeSubrange(start...)
        let listed = made.filter(\.isListed)
        if listed.count > 1 { unsupported("a list row of several elements") }
        if isHeader && !listed.isEmpty { unsupported("a list section header") }
        if listed.contains(where: { $0.kind != .text && $0.kind != .group }) { unsupported("a list row holding a control, image or shape") }
        let cell = view.convert(view.bounds, to: view.window)
        for index in made.indices where made[index].kind == .text { made[index].frame = cell }
        rows.append((view, made))
        return preferences
    }

    func slider(_ view: UIView, enabled: Bool, in rect: CGRect) {
        if collecting && !enabled { view.accessibilityTraits = [.adjustable, .notEnabled] }
        add(HostedElement(kind: .slider, frame: rect, traits: .adjustable, view: view))
    }

    func button(_ isButton: Bool, enabled: Bool, in rect: CGRect, _ draw: () -> Preferences) -> Preferences {
        let start = elements.count
        let preferences = draw()
        guard isButton, collecting else { return preferences }
        let parts = elements[start...].filter(\.isListed)
        if parts.count > 1 { unsupported("a button label of several elements") }
        if parts.first?.kind == .image { unsupported("a button labelled by an image") }
        let frame = parts.first?.frame ?? rect
        let label = parts.first?.label
        elements.removeSubrange(start...)
        add(HostedElement(kind: .button, frame: frame, label: label, traits: enabled ? .button : [.button, .notEnabled]))
        return preferences
    }

    func toggle(_ control: UIView, isOn: Bool, enabled: Bool, in rect: CGRect, _ draw: () -> Preferences) -> Preferences {
        let start = elements.count
        let preferences = draw()
        guard collecting else { return preferences }
        let parts = elements[start...].filter(\.isListed)
        if parts.count > 1 { unsupported("a toggle label of several elements") }
        elements.removeSubrange(start...)
        var traits: UIAccessibilityTraits = [.button, .toggleButton]
        if !enabled { traits.formUnion(.notEnabled) }
        // The switch is kept from pass to pass, so it is written both ways.
        control.accessibilityTraits = traits
        add(HostedElement(kind: .toggle, frame: rect, label: parts.first?.label, value: isOn ? "1" : "0", traits: traits))
        return preferences
    }

    /// Draws a modified view and applies the writes, innermost first, to the elements it made.
    func apply(_ writes: [AccessibilityWrite], environment: EnvironmentValues, _ draw: () -> Preferences) -> Preferences {
        let start = elements.count
        let preferences = draw()
        guard collecting else { return preferences }
        modified = true
        var made = Array(elements[start...])
        check(writes, reaching: made)
        for write in writes { apply(write, to: &made, environment: environment) }
        elements.replaceSubrange(start..., with: made)
        return preferences
    }

    // Cases no recording shows, where applying the writes would be a guess.
    private func check(_ writes: [AccessibilityWrite], reaching made: [HostedElement]) {
        let changes = writes.contains { write in
            switch write {
            case .identifier, .hint, .hintResource: false
            default: true
            }
        }
        if changes { changed = true }
        if made.count > 1 && made.contains(where: \.latent) {
            nashiUnimplemented("an accessibility modifier on a color or shape beside other content")
        }
        if changes && made.contains(where: { $0.kind == .list }) {
            nashiUnimplemented("an accessibility modifier on a List")
        }
        // The writes of one view come in one call, so what is hidden on entry was hidden further in.
        if made.contains(where: \.hidden) && writes.contains(where: { if case .hidden(false) = $0 { true } else { false } }) {
            nashiUnimplemented("View.accessibilityHidden(false) around a hidden view")
        }
    }

    private func apply(_ write: AccessibilityWrite, to made: inout [HostedElement], environment: EnvironmentValues) {
        func each(_ change: (inout HostedElement) -> Void) {
            for index in made.indices {
                made[index].latent = false
                change(&made[index])
            }
        }
        switch write {
        case .label(let text):
            let label = text.resolvedContent(in: environment)
            each { $0.label = label }
        case .labelResource(let resource):
            let label = String(localized: resource)
            each { $0.label = label }
        case .value(let text):
            let value = text.resolvedContent(in: environment)
            each { $0.value = value }
        case .valueResource(let resource):
            let value = String(localized: resource)
            each { $0.value = value }
        // A tree holds neither a hint nor an identifier; writing one still makes an element.
        case .identifier, .hint, .hintResource:
            each { _ in }
        case .addTraits(let traits):
            let added = traits.uiTraits
            // A slider and a container drop added traits.
            each {
                guard $0.kind != .slider && $0.kind != .group else { return }
                $0.traits.formUnion(added)
                if traits.contains(.isModal) { $0.modal = true }
            }
        case .removeTraits(let traits):
            let removed = traits.uiTraits
            each {
                $0.traits.subtract(removed)
                if traits.contains(.isModal) { $0.modal = false }
            }
        case .hidden(let hidden):
            each { $0.hidden = hidden }
        case .element(let behavior):
            made = [element(behavior, of: made)]
        }
    }

    private func element(_ behavior: AccessibilityChildBehavior, of children: [HostedElement]) -> HostedElement {
        guard let first = children.first else { nashiUnimplemented("View.accessibilityElement(children:) without content") }
        let frame = children.dropFirst().reduce(first.frame) { $0.union($1.frame) }
        var result = HostedElement(kind: behavior == .contain ? .group : .text, frame: frame)
        // The children leave the list, but a view among them stays an element of its own. Only
        // `contain` keeps what was written to it.
        for child in children {
            if behavior == .contain { write(child) } else { child.view?.isAccessibilityElement = !child.hidden }
        }
        guard behavior == .combine else { return result }
        // A hidden child adds nothing, and neither does an image without a label.
        let parts = children.filter { $0.isListed && !($0.kind == .image && $0.label == nil) }
        if parts.contains(where: \.modal) { nashiUnimplemented("AccessibilityChildBehavior.combine of a modal element") }
        let sliders = parts.filter { $0.kind == .slider }
        if sliders.count > 1 { nashiUnimplemented("AccessibilityChildBehavior.combine of several sliders") }
        let controls = parts.filter { $0.kind == .button || $0.kind == .toggle }
        let others = parts.filter { $0.kind != .button && $0.kind != .toggle }
        func label(_ element: HostedElement) -> String? { element.label ?? element.view?.accessibilityLabel }
        // A control beside labelled content gives up its label, which becomes a custom action.
        var labels = others.compactMap(label)
        if labels.isEmpty { labels = Array(controls.prefix(1)).compactMap(label) }
        let valued = others.isEmpty ? Array(controls.prefix(1)) : parts
        let values = valued.compactMap { $0.value ?? $0.view?.accessibilityValue }
        result.label = labels.isEmpty ? nil : labels.joined(separator: ", ")
        result.value = values.isEmpty ? nil : values.joined(separator: ", ")
        if !sliders.isEmpty {
            result.traits = sliders[0].view?.accessibilityTraits ?? .adjustable
            if !controls.isEmpty { result.traits.formUnion(.button) }
        } else {
            for part in controls.isEmpty ? others.filter({ $0.kind != .image }) : controls {
                result.traits.formUnion(part.traits)
            }
        }
        return result
    }

    private func write(_ element: HostedElement) {
        guard let view = element.view else { return }
        view.isAccessibilityElement = element.isListed
        if let label = element.label { view.accessibilityLabel = label }
        if let value = element.value { view.accessibilityValue = value }
    }

    func publish(to host: UIView) {
        guard active, modified else {
            nashiSetHostedElements(host, nil)
            return
        }
        if let unknown {
            if changed { nashiUnimplemented("the accessibility elements of \(unknown)") }
            // Only hints and identifiers were written: the tree reads as it does without them.
            nashiSetHostedElements(host, nil)
            return
        }
        for row in rows { list(row.elements, on: row.view) }
        list(elements, on: host)
    }

    private func list(_ elements: [HostedElement], on view: UIView) {
        var listed: [(String?, String?, UInt64, CGRect)] = []
        for element in elements { write(element) }
        // A modal element is listed without its siblings.
        var shown = elements.filter(\.isListed)
        let modal = shown.filter(\.modal)
        if modal.count > 1 { nashiUnimplemented("the accessibility elements beside several modal elements") }
        if !modal.isEmpty { shown = modal }
        for element in shown {
            if element.disabled { nashiUnimplemented("the accessibility elements of a disabled Text") }
            if let view = element.view {
                listed.append((view.accessibilityLabel, view.accessibilityValue, view.accessibilityTraits.rawValue,
                               element.frame))
            } else {
                // A toggle button without a value reads off.
                let value = element.value ?? (element.traits.contains(.toggleButton) ? "0" : nil)
                listed.append((element.label, value, element.traits.rawValue, element.frame))
            }
        }
        nashiSetHostedElements(view, listed)
    }
}

@_silgen_name("_NashiSetHostedElements")
@MainActor
private func nashiSetHostedElements(_ view: UIView, _ elements: [(String?, String?, UInt64, CGRect)]?)
