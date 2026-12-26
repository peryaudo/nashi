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
    // A shape or an empty text is an element only once a modifier reaches it.
    var latent = false
    var symbol = false
    var hidden = false
    var modal = false
    // A slider is its own element, so writes go to the view.
    var view: UIView?

    var isListed: Bool { !latent && !hidden }
    var isControl: Bool { [.button, .toggle, .progress, .picker].contains(kind) }
}

// The labels iOS gives the symbols recorded (Tests/ElementsOfRowsApp).
private let symbolLabels = ["star": "Favorite", "chevron.right": "Forward"]

@MainActor internal final class AccessibilityElements {
    private var elements: [HostedElement] = []
    private var active = false
    var modified = false
    // A list's rows list their elements on their own cells.
    private var rows: [(view: UIView, elements: [HostedElement])] = []
    private var screens: [[HostedElement]] = []

    func begin(active: Bool) {
        self.active = active
        elements.removeAll()
        modified = false
        rows.removeAll()
        screens.removeAll()
    }

    var collecting: Bool { active && !HiddenLayout.active }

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

    func symbol(_ name: String, in rect: CGRect) {
        add(HostedElement(kind: .image, frame: rect, label: symbolLabels[name], traits: .image, symbol: true))
    }

    // The spinner of a `ProgressView()`: an animating indicator.
    func progress(enabled: Bool, in rect: CGRect) {
        add(HostedElement(kind: .progress, frame: rect, value: "1",
                          traits: enabled ? .updatesFrequently : [.updatesFrequently, .notEnabled]))
    }

    // A segmented picker is one entry here; its control lists the segments.
    func picker(in rect: CGRect) {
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
        // A row of nothing but colors and shapes is one element.
        if !made.isEmpty && made.allSatisfy({ $0.latent && $0.kind == .shape && !$0.hidden }) {
            made = [HostedElement(kind: .shape, frame: union(made) ?? made[0].frame)]
        }
        let listed = made.filter(\.isListed)
        // Of a header's elements the first is the header.
        if isHeader, let first = made.firstIndex(where: \.isListed) { made[first].traits.formUnion(.header) }
        let cell = view.convert(view.bounds, to: view.window)
        for index in made.indices {
            // A slider, a field, a segmented control and a container keep their own frames, as do elements
            // side by side.
            if listed.count == 1 && ![.slider, .field, .picker, .group].contains(made[index].kind) {
                made[index].frame = cell
            }
        }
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
        let made = elements[start...]
        let parts = made.filter(\.isListed)
        // A button labelled by a control is that control.
        if let control = parts.first(where: { [.toggle, .slider, .field, .picker].contains($0.kind) }) {
            elements.replaceSubrange(start..., with: [control])
            return preferences
        }
        // The frame covers the label's colors and shapes too.
        let frame = union(made.filter { !$0.hidden && ($0.kind == .shape || !$0.latent) }) ?? rect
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
        // An element behavior covers colors and shapes itself.
        if case .element? = writes.first {} else { absorbLatent(&made) }
        for write in writes { apply(write, to: &made, environment: environment) }
        elements.replaceSubrange(start..., with: made)
        return preferences
    }

    // Colors, shapes and empty texts a modifier reaches add no element beside other content. A color or
    // shape beside one element joins it; beside several it leaves them as they are.
    private func absorbLatent(_ made: inout [HostedElement]) {
        let latent = made.filter(\.latent)
        guard made.count > 1, !latent.isEmpty else { return }
        var others = made.filter { !$0.latent }
        let shapes = latent.filter { $0.kind == .shape }
        if others.isEmpty {
            var result = shapes.first ?? latent[0]
            result.frame = union(shapes) ?? result.frame
            others = [result]
        } else if others.count == 1 {
            others[0].frame = union(others + shapes) ?? others[0].frame
        }
        made = others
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
            // A slider, a container and a segmented control drop added traits.
            each {
                guard ![.slider, .group, .container, .picker].contains($0.kind) else { return }
                $0.traits.formUnion(added)
                if traits.contains(.isModal) { $0.modal = true }
            }
        case .removeTraits(let traits):
            let removed = traits.uiTraits
            each {
                guard ![.container, .picker].contains($0.kind) else { return }
                $0.traits.subtract(removed)
                if traits.contains(.isModal) { $0.modal = false }
            }
        case .hidden(let hidden):
            each { $0.hidden = hidden }
        case .element(let behavior):
            // A List and a navigation stack keep their entries.
            let containers = made.filter { $0.kind == .container }
            let others = made.filter { $0.kind != .container }
            made = (others.isEmpty ? [] : [element(behavior, of: others)]) + containers
        }
    }

    private func element(_ behavior: AccessibilityChildBehavior, of children: [HostedElement]) -> HostedElement {
        let frame = union(children) ?? children[0].frame
        var result = HostedElement(kind: behavior == .contain ? .group : .text, frame: frame)
        // The children leave the list, but a view among them stays an element of its own. Only
        // `contain` keeps what was written to it.
        for child in children {
            if behavior == .contain { write(child) } else { child.view?.isAccessibilityElement = !child.hidden }
        }
        guard behavior == .combine else { return result }
        if children.contains(where: { $0.kind == .field }) {
            nashiUnimplemented("AccessibilityChildBehavior.combine of a TextField")
        }
        // A hidden child adds nothing, and neither does an image without a label.
        let listed = children.filter(\.isListed)
        let parts = listed.filter { !($0.kind == .image && $0.label == nil) }
        result.modal = parts.contains(where: \.modal)
        let sliders = parts.filter { $0.kind == .slider }
        let controls = parts.filter(\.isControl)
        let others = parts.filter { !$0.isControl }
        func label(_ element: HostedElement) -> String? { element.label ?? element.view?.accessibilityLabel }
        // A control beside labelled content gives up its label, which becomes a custom action.
        var labels = others.compactMap(label)
        if labels.isEmpty { labels = Array(controls.prefix(1)).compactMap(label) }
        let valued = others.isEmpty ? Array(controls.prefix(1)) : parts
        let values = valued.compactMap { $0.value ?? $0.view?.accessibilityValue }
        result.label = joined(labels)
        result.value = joined(values)
        if controls.isEmpty && sliders.isEmpty {
            // An image's trait counts only where there is nothing else.
            let content = others.filter { $0.kind != .image }
            for part in content.isEmpty ? listed : content { result.traits.formUnion(part.traits) }
            return result
        }
        // Beside a control the content's own traits are dropped, and those written to it stay.
        let plain: UIAccessibilityTraits = [.staticText, .image, .notEnabled]
        let written = others.filter { $0.kind != .slider }.reduce(into: UIAccessibilityTraits()) {
            $0.formUnion($1.traits.subtracting(plain))
        }
        if let slider = sliders.first {
            result.traits = slider.view?.accessibilityTraits ?? .adjustable
            if !controls.isEmpty { result.traits.formUnion(.button) }
        } else if !written.contains(.header) {
            // A header takes the place of the controls' traits.
            for control in controls { result.traits.formUnion(control.traits) }
        }
        result.traits.formUnion(written)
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
    func publish(to host: UIView, rightToLeft: Bool, placing: (CGRect) -> CGRect) {
        // Without a modifier, only a screen of texts and symbols is listed (Tests/TextContentsApp).
        let textsAlone = rows.isEmpty && screens.isEmpty && elements.contains { $0.kind == .text }
            && elements.allSatisfy { $0.kind == .text || $0.symbol }
        guard active, modified || textsAlone else {
            nashiSetHostedElements(host, nil)
            return
        }
        func list(_ elements: [HostedElement]) -> [(String?, String?, UInt64, CGRect)] {
            listing(elements, rightToLeft: rightToLeft, placing: placing)
        }
        for row in rows { nashiSetHostedElements(row.view, list(row.elements)) }
        nashiSetHostedElements(host, ([elements] + screens).flatMap(list))
    }

    // Elements are listed line by line, not in the order their views were built: those whose centres lie
    // within the height of a line's first element go from the leading side.
    private func readingOrder(_ elements: [HostedElement], rightToLeft: Bool) -> [HostedElement] {
        let down = elements.enumerated().sorted {
            ($0.element.frame.midY, $0.offset) < ($1.element.frame.midY, $1.offset)
        }
        var lines: [[(offset: Int, element: HostedElement)]] = []
        for item in down {
            if let first = lines.last?.first, item.element.frame.midY < first.element.frame.maxY {
                lines[lines.count - 1].append(item)
            } else {
                lines.append([item])
            }
        }
        func leading(_ frame: CGRect) -> CGFloat { rightToLeft ? -frame.maxX : frame.minX }
        return lines.flatMap { line in
            line.sorted { (leading($0.element.frame), $0.offset) < (leading($1.element.frame), $1.offset) }.map(\.element)
        }
    }

    private func listing(_ elements: [HostedElement], rightToLeft: Bool,
                         placing: (CGRect) -> CGRect) -> [(String?, String?, UInt64, CGRect)] {
        var listed: [(String?, String?, UInt64, CGRect)] = []
        for element in elements { write(element) }
        // Modal elements are listed without their siblings.
        var shown = elements.filter(\.isListed)
        let modal = shown.filter(\.modal)
        if !modal.isEmpty { shown = modal }
        for element in readingOrder(shown, rightToLeft: rightToLeft) {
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
