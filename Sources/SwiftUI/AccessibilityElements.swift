// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import UIKit
internal import NashiRuntime

// The elements a hosting view lists for an accessibility client. The rules and the recording they come
// from: docs/spec/SwiftUI/AccessibilityModifiers.md, "Under an accessibility client".

internal struct HostedElement {
    // A container is a List or a navigation stack, listed as one entry.
    enum Kind { case text, image, shape, button, toggle, slider, progress, picker, field, group, container }
    var kind: Kind
    var frame: CGRect
    var label: String?
    var value: String?
    var traits: UIAccessibilityTraits = .none
    // A shape is an element only once a modifier reaches it.
    var latent = false
    var hidden = false
    var modal = false
    // A slider is its own element, so writes go to the view.
    var view: UIView?

    var isListed: Bool { !latent && !hidden }
}

@MainActor internal final class AccessibilityElements {
    private var elements: [HostedElement] = []
    private var active = false
    var modified = false
    // Whether a write changes what a tree holds; neither a hint nor an identifier does.
    private var changed = false
    // Content whose elements are not known. It matters only where a write changes the list.
    private var unknown: String?
    // A list's rows list their elements on their own cells.
    private var rows: [(view: UIView, elements: [HostedElement])] = []
    private var screens: [[HostedElement]] = []

    func begin(active: Bool) {
        self.active = active
        elements.removeAll()
        modified = false
        changed = false
        unknown = nil
        rows.removeAll()
        screens.removeAll()
    }

    var collecting: Bool { active && !HiddenLayout.active }

    func unsupported(_ content: String) {
        if collecting { unknown = content }
    }

    func add(_ element: HostedElement) {
        if collecting { elements.append(element) }
    }

    func text(_ content: String, enabled: Bool, changing: Bool = false, in rect: CGRect) {
        var traits: UIAccessibilityTraits = enabled ? .staticText : [.staticText, .notEnabled]
        // A date style that follows the clock (Tests/TextContentsApp, SwiftUI/TextContents memo).
        if changing { traits.formUnion(.updatesFrequently) }
        add(HostedElement(kind: .text, frame: rect, label: content, traits: traits, latent: content.isEmpty))
    }

    func shape(in rect: CGRect) {
        add(HostedElement(kind: .shape, frame: rect, latent: true))
    }

    // An image made from a `UIImage` has no label of its own.
    func image(in rect: CGRect) {
        add(HostedElement(kind: .image, frame: rect, traits: .image))
    }

    // The spinner of a `ProgressView()`: an animating indicator.
    func progress(enabled: Bool, in rect: CGRect) {
        add(HostedElement(kind: .progress, frame: rect, value: "1",
                          traits: enabled ? .updatesFrequently : [.updatesFrequently, .notEnabled]))
    }

    // A segmented picker is one entry here; its control lists the segments.
    func picker(enabled: Bool, in rect: CGRect) {
        if !enabled { unsupported("a disabled Picker") }
        add(HostedElement(kind: .picker, frame: rect))
    }

    func container(in rect: CGRect) {
        add(HostedElement(kind: .container, frame: rect))
    }

    /// The layout of a navigation container: the hosting view lists one entry for it, and its content's
    /// elements apart from the other elements.
    func container(_ layout: ViewLayout, engine: ViewEngine) -> ViewLayout {
        var result = layout
        let draw = layout.draw
        result.draw = { rect, proposal in
            guard self.collecting, let host = engine.host else { return draw(rect, proposal) }
            let area = engine.safeArea(of: host)
            let top = rect.minY <= area.frame.minY + area.container.top ? area.container.top : 0
            let bottom = rect.maxY >= area.frame.maxY - area.container.bottom ? area.container.bottom : 0
            self.container(in: CGRect(x: rect.minX, y: rect.minY - top, width: rect.width,
                                      height: rect.height + top + bottom))
            let start = self.elements.count
            let preferences = draw(rect, proposal)
            self.screens.append(Array(self.elements[start...]))
            self.elements.removeSubrange(start...)
            return preferences
        }
        return result
    }

    /// Draws a row of a list into the content view of its cell. A row of one element takes the cell's frame.
    func row(_ view: UIView, isHeader: Bool, _ draw: () -> Preferences) -> Preferences {
        let start = elements.count
        let preferences = draw()
        guard collecting else { return preferences }
        var made = Array(elements[start...])
        elements.removeSubrange(start...)
        let listed = made.filter(\.isListed)
        if listed.count > 1 && (isHeader || listed.contains(where: { $0.kind != .text })) {
            unsupported("a list row of several elements")
        }
        if listed.contains(where: { [.image, .shape, .progress, .picker, .field, .container].contains($0.kind) }) {
            unsupported("a list row holding an image, shape, indicator, picker or container")
        }
        if isHeader && listed.contains(where: { $0.kind != .text }) { unsupported("a list section header of no text") }
        let cell = view.convert(view.bounds, to: view.window)
        for index in made.indices {
            if isHeader { made[index].traits.formUnion(.header) }
            // A slider and a container keep their own frames, as do texts side by side.
            if listed.count == 1 && made[index].kind != .slider && made[index].kind != .group {
                made[index].frame = cell
            }
        }
        rows.append((view, made))
        return preferences
    }

    /// A list row drawn without the writes around it.
    func listRow(without writes: [AccessibilityWrite]) {
        guard collecting, let member = writes.lazy.compactMap(\.changingMember).first else { return }
        nashiUnimplemented("\(member) on the rows of a List")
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
        if parts.contains(where: { $0.kind != .text && $0.kind != .image }) {
            unsupported("a button label holding more than texts and images")
        }
        let frame = union(parts) ?? rect
        elements.removeSubrange(start...)
        add(HostedElement(kind: .button, frame: frame, label: joined(parts.compactMap(\.label)),
                          traits: enabled ? .button : [.button, .notEnabled]))
        return preferences
    }

    func toggle(_ control: UIView, isOn: Bool, enabled: Bool, in rect: CGRect, _ draw: () -> Preferences) -> Preferences {
        let start = elements.count
        let preferences = draw()
        guard collecting else { return preferences }
        let label = joined(elements[start...].filter(\.isListed).compactMap(\.label))
        elements.removeSubrange(start...)
        var traits: UIAccessibilityTraits = [.button, .toggleButton]
        if !enabled { traits.formUnion(.notEnabled) }
        // The switch is kept from pass to pass, so it is written both ways.
        control.accessibilityTraits = traits
        add(HostedElement(kind: .toggle, frame: rect, label: label, value: isOn ? "1" : "0", traits: traits))
        return preferences
    }

    private func union(_ elements: [HostedElement]) -> CGRect? {
        elements.first.map { first in elements.dropFirst().reduce(first.frame) { $0.union($1.frame) } }
    }

    private func joined(_ strings: [String]) -> String? {
        strings.isEmpty ? nil : strings.joined(separator: ", ")
    }

    /// Draws a modified view and applies the writes, innermost first, to the elements it made.
    func apply(_ writes: [AccessibilityWrite], environment: EnvironmentValues, _ draw: () -> Preferences) -> Preferences {
        let start = elements.count
        let preferences = draw()
        guard collecting else { return preferences }
        modified = true
        var made = Array(elements[start...])
        absorbShapes(&made, writes)
        check(writes, reaching: made)
        for write in writes { apply(write, to: &made, environment: environment) }
        elements.replaceSubrange(start..., with: made)
        return preferences
    }

    // Colors and shapes a modifier reaches add no element of their own: one beside a text or button
    // joins it, and one behind several leaves them as they are. `combine` covers them itself.
    private func absorbShapes(_ made: inout [HostedElement], _ writes: [AccessibilityWrite]) {
        let shapes = made.filter { $0.latent && $0.kind == .shape }
        guard made.count > 1, !shapes.isEmpty, !combines(writes) else { return }
        let others = made.filter { !($0.latent && $0.kind == .shape) }
        let changesElement = writes.contains { if case .element = $0 { true } else { false } }
        let behind = shapes.allSatisfy { shape in
            others.allSatisfy { shape.frame.insetBy(dx: -0.5, dy: -0.5).contains($0.frame) }
        }
        if changesElement || (others.count > 1 && !behind)
            || others.contains(where: { $0.latent || ($0.kind != .text && $0.kind != .button) }) {
            nashiUnimplemented("an accessibility modifier on a color or shape beside this content")
        }
        if others.count > 1 {
            made = others
            return
        }
        var result = others.first ?? shapes[0]
        result.frame = union(made) ?? result.frame
        made = [result]
    }

    // Whether the innermost write combines the elements it reaches.
    private func combines(_ writes: [AccessibilityWrite]) -> Bool {
        if case .element(let behavior)? = writes.first { behavior == .combine } else { false }
    }

    // Cases no recording shows, where applying the writes would be a guess.
    private func check(_ writes: [AccessibilityWrite], reaching made: [HostedElement]) {
        let changes = writes.contains { $0.changingMember != nil }
        if changes { changed = true }
        if made.count > 1 && !combines(writes) && made.contains(where: \.latent) {
            nashiUnimplemented("an accessibility modifier on an empty text beside other content")
        }
        if made.contains(where: { $0.kind == .picker }) && writes.contains(where: { write in
            switch write {
            case .label, .labelResource, .hidden, .identifier, .hint, .hintResource: false
            default: true
            }
        }) {
            nashiUnimplemented("an accessibility modifier other than a label or a hidden flag on a Picker")
        }
        if changes && made.contains(where: { $0.kind == .container }) {
            nashiUnimplemented("an accessibility modifier on a List or a navigation container")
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
        let frame = union(children) ?? first.frame
        var result = HostedElement(kind: behavior == .contain ? .group : .text, frame: frame)
        // The children leave the list, but a view among them stays an element of its own. Only
        // `contain` keeps what was written to it.
        for child in children {
            if behavior == .contain { write(child) } else { child.view?.isAccessibilityElement = !child.hidden }
        }
        guard behavior == .combine else { return result }
        if children.contains(where: { $0.kind == .progress || $0.kind == .picker }) {
            nashiUnimplemented("AccessibilityChildBehavior.combine of a ProgressView or a Picker")
        }
        if children.contains(where: { $0.kind == .field }) {
            nashiUnimplemented("AccessibilityChildBehavior.combine of a TextField")
        }
        // A hidden child adds nothing, and neither does an image without a label.
        let parts = children.filter { $0.isListed && !($0.kind == .image && $0.label == nil) }
        result.modal = parts.contains(where: \.modal)
        let sliders = parts.filter { $0.kind == .slider }
        let controls = parts.filter { $0.kind == .button || $0.kind == .toggle }
        let others = parts.filter { $0.kind != .button && $0.kind != .toggle }
        func label(_ element: HostedElement) -> String? { element.label ?? element.view?.accessibilityLabel }
        // A control beside labelled content gives up its label, which becomes a custom action.
        var labels = others.compactMap(label)
        if labels.isEmpty { labels = Array(controls.prefix(1)).compactMap(label) }
        let valued = others.isEmpty ? Array(controls.prefix(1)) : parts
        let values = valued.compactMap { $0.value ?? $0.view?.accessibilityValue }
        result.label = joined(labels)
        result.value = joined(values)
        // A header beside a control leaves the header trait alone.
        let beside = controls.isEmpty && sliders.isEmpty ? [] : others.filter { $0.kind != .slider }
        let plain: UIAccessibilityTraits = [.staticText, .image, .header, .notEnabled]
        if beside.contains(where: { !$0.traits.subtracting(plain).isEmpty }) {
            nashiUnimplemented("AccessibilityChildBehavior.combine of a written trait beside a control")
        }
        if beside.contains(where: { $0.traits.contains(.header) }) {
            if !sliders.isEmpty { nashiUnimplemented("AccessibilityChildBehavior.combine of a header and a slider") }
            result.traits = .header
        } else if !sliders.isEmpty {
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
        // A field's traits are written to its element; a slider and a switch set their own.
        if element.kind == .field { view.accessibilityTraits = element.traits }
    }

    // `placing` takes a frame of the layout to where the window shows it.
    func publish(to host: UIView, placing: (CGRect) -> CGRect) {
        // Without a modifier, only a screen of texts alone is listed (Tests/TextContentsApp).
        let textsAlone = unknown == nil && rows.isEmpty && screens.isEmpty
            && !elements.isEmpty && elements.allSatisfy { $0.kind == .text }
        guard active, modified || textsAlone else {
            nashiSetHostedElements(host, nil)
            return
        }
        // A modal element is listed without its siblings, whatever they are.
        if let unknown, !elements.contains(where: { $0.modal && $0.isListed }) {
            if changed { nashiUnimplemented("the accessibility elements of \(unknown)") }
            // Only hints and identifiers were written: the tree reads as it does without them.
            nashiSetHostedElements(host, nil)
            return
        }
        for row in rows { nashiSetHostedElements(row.view, listing(row.elements, placing: placing)) }
        nashiSetHostedElements(host, ([elements] + screens).flatMap { listing($0, placing: placing) })
    }

    private func listing(_ elements: [HostedElement], placing: (CGRect) -> CGRect) -> [(String?, String?, UInt64, CGRect)] {
        var listed: [(String?, String?, UInt64, CGRect)] = []
        for element in elements { write(element) }
        // Modal elements are listed without their siblings.
        var shown = elements.filter(\.isListed)
        let modal = shown.filter(\.modal)
        if !modal.isEmpty { shown = modal }
        for element in shown {
            if let view = element.view {
                listed.append((view.accessibilityLabel, view.accessibilityValue, view.accessibilityTraits.rawValue,
                               placing(element.frame)))
            } else {
                // A toggle button without a value reads off.
                let value = element.value ?? (element.traits.contains(.toggleButton) ? "0" : nil)
                listed.append((element.label, value, element.traits.rawValue, placing(element.frame)))
            }
        }
        return listed
    }
}

@_silgen_name("_NashiSetHostedElements")
@MainActor
private func nashiSetHostedElements(_ view: UIView, _ elements: [(String?, String?, UInt64, CGRect)]?)
