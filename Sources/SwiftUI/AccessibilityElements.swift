// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import UIKit
internal import NashiRuntime

// The elements a hosting view lists for an accessibility client. The rules and the recording they come
// from: docs/spec/SwiftUI/AccessibilityModifiers.md, "Under an accessibility client".

internal struct HostedElement {
    enum Kind { case text, image, shape, button, toggle, slider, group }
    var kind: Kind
    var frame: CGRect
    var label: String?
    var value: String?
    var traits: UIAccessibilityTraits = .none
    // A shape is an element only once a modifier reaches it.
    var latent = false
    var hidden = false
    // A slider is its own element, so writes go to the view.
    var view: UIView?

    var isListed: Bool { !latent && !hidden }
}

@MainActor internal final class AccessibilityElements {
    private var elements: [HostedElement] = []
    private var active = false
    private var modified = false
    // Content whose elements are not known. It matters only where a modifier asks for the list.
    private var unknown: String?

    func begin(active: Bool) {
        self.active = active
        elements.removeAll()
        modified = false
        unknown = nil
    }

    private var collecting: Bool { active && !HiddenLayout.active }

    func unsupported(_ content: String) {
        if collecting { unknown = content }
    }

    private func add(_ element: HostedElement) {
        if collecting { elements.append(element) }
    }

    func text(_ content: String, in rect: CGRect) {
        add(HostedElement(kind: .text, frame: rect, label: content, traits: .staticText, latent: content.isEmpty))
    }

    func shape(in rect: CGRect) {
        add(HostedElement(kind: .shape, frame: rect, latent: true))
    }

    // The default label of an image is not known; only a written one is listed.
    func image(in rect: CGRect) {
        add(HostedElement(kind: .image, frame: rect, traits: .image))
    }

    func slider(_ view: UIView, in rect: CGRect) {
        add(HostedElement(kind: .slider, frame: rect, traits: .adjustable, view: view))
    }

    func button(_ isButton: Bool, enabled: Bool, in rect: CGRect, _ draw: () -> Preferences) -> Preferences {
        let start = elements.count
        let preferences = draw()
        guard isButton, collecting else { return preferences }
        let parts = elements[start...].filter(\.isListed)
        if !enabled { unsupported("a disabled button") }
        if parts.count > 1 { unsupported("a button label of several elements") }
        let frame = parts.first?.frame ?? rect
        let label = parts.first?.label
        let kind: HostedElement.Kind = parts.first?.kind == .image && label == nil ? .image : .button
        elements.removeSubrange(start...)
        add(HostedElement(kind: kind, frame: frame, label: label, traits: .button))
        return preferences
    }

    func toggle(_ isOn: Bool, enabled: Bool, in rect: CGRect, _ draw: () -> Preferences) -> Preferences {
        let start = elements.count
        let preferences = draw()
        guard collecting else { return preferences }
        let parts = elements[start...].filter(\.isListed)
        if !enabled { unsupported("a disabled toggle") }
        if parts.count > 1 { unsupported("a toggle label of several elements") }
        elements.removeSubrange(start...)
        add(HostedElement(kind: .toggle, frame: rect, label: parts.first?.label, value: isOn ? "1" : "0",
                          traits: [.button, .toggleButton]))
        return preferences
    }

    /// Draws a modified view and applies the writes, innermost first, to the elements it made.
    func apply(_ writes: [AccessibilityWrite], environment: EnvironmentValues, _ draw: () -> Preferences) -> Preferences {
        let start = elements.count
        let preferences = draw()
        guard collecting else { return preferences }
        modified = true
        var made = Array(elements[start...])
        for write in writes { apply(write, to: &made, environment: environment) }
        elements.replaceSubrange(start..., with: made)
        return preferences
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
            each { if $0.kind != .slider && $0.kind != .group { $0.traits.formUnion(added) } }
        case .removeTraits(let traits):
            let removed = traits.uiTraits
            each { $0.traits.subtract(removed) }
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
        if behavior == .contain {
            // The children leave the list; a view among them keeps what was written to it.
            for child in children { write(child) }
        }
        guard behavior == .combine else { return result }
        let parts = children.filter(\.isListed)
        let adjusts = parts.contains { $0.kind == .slider }
        // Only toggles beside a slider are recorded.
        if adjusts && parts.contains(where: { $0.kind != .slider && $0.kind != .toggle }) {
            nashiUnimplemented("AccessibilityChildBehavior.combine of a slider with other content")
        }
        if adjusts && !parts.contains(where: { $0.kind == .toggle }) {
            nashiUnimplemented("AccessibilityChildBehavior.combine of sliders")
        }
        if parts.contains(where: { $0.kind == .image && $0.label != nil }) {
            nashiUnimplemented("AccessibilityChildBehavior.combine of a labelled image")
        }
        let controls = parts.filter { $0.kind == .button || $0.kind == .toggle }
        let others = parts.filter { $0.kind != .button && $0.kind != .toggle && $0.kind != .image }
        // Beside other content a control gives up its label, which becomes a custom action.
        let labels = (others.isEmpty ? Array(controls.prefix(1)) : others).compactMap { $0.label ?? $0.view?.accessibilityLabel }
        let values = parts.compactMap { $0.value ?? $0.view?.accessibilityValue }
        result.label = labels.isEmpty ? nil : labels.joined(separator: ", ")
        result.value = values.isEmpty ? nil : values.joined(separator: ", ")
        for part in controls.isEmpty || adjusts ? others : controls { result.traits.formUnion(part.traits) }
        // Beside a slider a toggle gives only the button trait.
        if adjusts { result.traits.formUnion(.button) }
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
        if let unknown { nashiUnimplemented("the accessibility elements of \(unknown)") }
        var listed: [(String?, String?, UInt64, CGRect)] = []
        for element in elements {
            write(element)
            guard element.isListed else { continue }
            if element.kind == .image && element.label == nil { nashiUnimplemented("the accessibility label of an Image") }
            if let view = element.view {
                listed.append((view.accessibilityLabel, view.accessibilityValue, view.accessibilityTraits.rawValue,
                               element.frame))
            } else {
                listed.append((element.label, element.value, element.traits.rawValue, element.frame))
            }
        }
        nashiSetHostedElements(host, listed)
    }
}

@_silgen_name("_NashiSetHostedElements")
@MainActor
private func nashiSetHostedElements(_ view: UIView, _ elements: [(String?, String?, UInt64, CGRect)]?)
