// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

@MainActor internal final class IndicatorContainer: UIView {
    private var timer: Timer?
    private var spokes: [CALayer] = []
    private var phase = 0
    private var lead: Float = 0
    /// The strongest spoke goes round clockwise; those behind it fade to a floor. At the first frame the turn
    /// is `lead` of a step past that spoke (SwiftUI/FormControls/control_size_spinner).
    func animate(_ spokes: [CALayer], lead: Float) {
        self.spokes = spokes
        self.lead = lead
        fade()
        timer = Timer.scheduledTimer(withTimeInterval: 1 / Double(spokes.count), repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            MainActor.assumeIsolated {
                self.phase = (self.phase + 1) % self.spokes.count
                self.fade()
            }
        }
    }
    private func fade() {
        for (index, spoke) in spokes.enumerated() {
            let age = (phase - index + spokes.count) % spokes.count
            spoke.opacity = max(0.32, 1 - 0.17 * (Float(age) + lead))
        }
    }
    func stop() {
        timer?.invalidate()
        timer = nil
    }
}

internal nonisolated struct CircularIndicator: View, LayoutView {
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        // SwiftUI/FormControls/control_size_spinner.
        let side: CGFloat = switch environment.controlSize {
        case .mini, .small: 14
        case .regular: 20
        case .large, .extraLarge: 37
        }
        return ViewLayout(count: 1, sizing: { _ in CGSize(width: side, height: side) }, draw: { rect, _ in
            engine.accessibility.progress(enabled: environment.isEnabled, in: rect)
            let image = node.hostedIndicator ?? UIImageView(frame: .zero)
            node.hostedIndicator = image
            // Untinted, the strongest spoke is the secondary label's color at the share a tint keeps in the light
            // style (control_size_spinner).
            let label = environment.resolved(.secondaryLabel)
            engine.drawIndicator(image, in: rect, tint: environment.tintColor,
                                 color: environment.spinnerColor(untinted: label.withAlphaComponent(label.cgColor.alpha * 0.855)))
            return [:]
        })
    }
}

internal nonisolated struct ProgressStyleLayoutView<Content: View, Style: ProgressViewStyle>: View, LayoutView {
    let content: Content
    let style: Style
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        guard style is CircularProgressViewStyle else { nashiUnimplemented("View.progressViewStyle(_:)") }
        return engine.build(content, node: node.child(0), environment: environment, revision: revision)
    }
}

// Form control measurements are from the FormControls layout probes.
// The recorded trees show each control in a private view of its layout size.
@MainActor internal final class FormControlContainer: UIView {}

internal struct PickerOption {
    let title: String
    var tag: Any? = nil
    var includeOptional = true
}

private protocol PickerOptional {
    static var wrappedType: Any.Type { get }
}
extension Optional: PickerOptional {
    static var wrappedType: Any.Type { Wrapped.self }
}

private enum SegmentedPickerStyleKey: EnvironmentKey {
    static let defaultValue = false
}

internal nonisolated struct PickerStyleLayoutView<Content: View, Style: PickerStyle>: View, LayoutView {
    let content: Content
    let style: Style
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var next = environment
        next[SegmentedPickerStyleKey.self] = style is SegmentedPickerStyle
        return engine.build(content, node: node.child(0), environment: next, revision: revision)
    }
}

internal nonisolated struct TagLayoutView<Content: View, Tag: Hashable>: View, LayoutView {
    let content: Content
    let tag: Tag
    let includeOptional: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var environment = environment
        environment.passTabTag()
        var result = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        for index in result.options.indices {
            result.options[index].tag = tag as Any
            result.options[index].includeOptional = includeOptional
        }
        return result
    }
}

private func formWidth(_ offer: CGFloat, ideal: CGFloat) -> CGFloat {
    offer.isNaN || offer == .greatestFiniteMagnitude ? ideal : max(0, offer)
}

// Internal Swift ABI entry points defined in UIKit/UIControl.swift.
@_silgen_name("_NashiConfigureHostedSwitch")
@MainActor
private func nashiConfigureHostedSwitch(_ control: UISwitch)

@_silgen_name("_NashiSetSegments")
@MainActor
private func nashiSetSegments(_ control: UISegmentedControl, _ titles: [String], _ frames: [CGRect])

@_silgen_name("_NashiDrawSegments")
@MainActor
private func nashiDrawSegments(_ control: UISegmentedControl, dark: Bool)

@MainActor private func formPart(in parent: UIView, frame: CGRect, color: UIColor? = nil, radius: CGFloat = 0) -> UIView {
    let part = UIView(frame: frame)
    part.backgroundColor = color
    part.layer.cornerRadius = radius
    parent.addSubview(part)
    return part
}

@MainActor private enum FormThumbLook {
    static let size = CGSize(width: 37, height: 24)
    static let margin: CGFloat = 13
    static let shadow: CGImage? = {
        let scale: CGFloat = 3
        let area = CGRect(origin: .zero, size: size).insetBy(dx: -margin, dy: -margin)
        let width = Int(area.width * scale), height = Int(area.height * scale)
        guard let context = CGContext(data: nil, width: width, height: height,
                                      bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.translateBy(x: margin * scale, y: CGFloat(height) - margin * scale)
        context.scaleBy(x: scale, y: -scale)
        let radius = size.height / 2
        let capsule = CGPath(roundedRect: CGRect(origin: .zero, size: size),
                             cornerWidth: radius, cornerHeight: radius, transform: nil)
        context.addRect(area)
        context.addPath(capsule)
        context.clip(using: .evenOdd)
        // The launch samples in Tests/SliderThumbApp show a faint shadow on both sides of the capsule.
        let shade = UIColor(white: 0, alpha: 0.14).cgColor
        context.setShadow(offset: CGSize(width: 0, height: -scale), blur: 12 * scale, color: UIColor.black.cgColor)
        context.setFillColor(shade)
        context.addPath(capsule)
        context.fillPath()
        return context.makeImage()
    }()
}

/// `drawn` paints the white thumb in a layer, so that the views stay those of the recorded trees: in a slider
/// (SwiftUI/Tint/slider_parts_tinted) and a switch (SwiftUI/Tint/toggle_track_at_rest).
@MainActor private func formThumb(in parent: UIView, frame: CGRect, tint: UIColor? = nil, drawn: Bool = false) {
    let container = formPart(in: parent, frame: frame)
    container.tintColor = tint
    _ = formPart(in: container, frame: container.bounds, color: .white, radius: .nan)
    guard drawn, container.bounds.width > 0, container.bounds.height > 0 else { return }
    if let image = FormThumbLook.shadow {
        let shadow = CALayer()
        let margin = FormThumbLook.margin
        shadow.frame = container.bounds.insetBy(dx: -margin, dy: -margin)
        shadow.contents = image
        shadow.nashiScreenOnly = true
        container.layer.addSublayer(shadow)
    }
    let thumb = CALayer()
    thumb.frame = container.bounds
    thumb.cornerRadius = container.bounds.height / 2
    thumb.backgroundColor = UIColor.white.cgColor
    container.layer.addSublayer(thumb)
}

/// The track of a switch that was turned on after it first showed, which its views leave unpainted.
@MainActor private func drawTurnedOnTrack(_ color: UIColor, in track: UIView) {
    let fill = CALayer()
    fill.frame = track.bounds
    fill.cornerRadius = track.bounds.height / 2
    fill.backgroundColor = color.cgColor
    track.layer.addSublayer(fill)
}

extension Divider: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let vertical = dividerAxis.value == true
        let pixel = 1 / UIScreen.main.scale
        return ViewLayout(count: 1, sizing: { offer in
            vertical ? CGSize(width: pixel, height: idealDimension(offer.height)) : CGSize(width: idealDimension(offer.width), height: pixel)
        }, draw: { rect, _ in
            // The recorded line covers one whole pixel.
            var line = rect
            let scale = UIScreen.main.scale
            line.origin = CGPoint(x: (rect.minX * scale).rounded() / scale, y: (rect.minY * scale).rounded() / scale)
            // SwiftUI/Appearance/light_divider_white_ground, light_divider_black_ground and
            // light_divider_colored_ground; the white one records the dark color too.
            engine.drawColor(environment.colorScheme == .dark
                ? UIColor(red: 84.0 / 255, green: 84.0 / 255, blue: 88.0 / 255, alpha: 0.6)
                : UIColor(red: 60.0 / 255, green: 60.0 / 255, blue: 67.0 / 255, alpha: 0.29), in: line)
            return [:]
        }).textless()
    }
}

extension Toggle: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let value = EvaluationContext.evaluate(on: node) { isOn.wrappedValue }
        let label = titledLabel(label, engine: engine, node: node.child(0), environment: environment, revision: revision)
        let reserved: CGFloat = 69
        // In a list's row a switch without a label is the row's content itself (SwiftUI/Tint/toggle_track_written_form_light).
        let alone = label.count == 0 && engine.isBuildingList && !environment[ListHeaderKey.self]
        let minimumHeight = alone ? 28 : minimumToggleHeight(engine: engine, environment: environment)
        func labelSize(_ offer: CGSize) -> CGSize {
            label.size(CGSize(width: offer.width.isNaN ? .nan : max(0, offer.width - reserved), height: offer.height))
        }
        return ViewLayout(count: 1, sizing: { offer in
            let measured = labelSize(offer)
            return CGSize(width: max(reserved + measured.width, formWidth(offer.width, ideal: 0)), height: max(minimumHeight, measured.height))
        }, draw: { rect, _ in
            let size = labelSize(rect.size)
            let labelRect = placed(size, in: rect, alignment: .leading, environment: environment)
            guard !HiddenLayout.active else { return label.render(in: labelRect) }
            let slot = placed(CGSize(width: 61, height: 28), in: rect, alignment: alone ? .leading : .trailing, environment: environment)
            let controlRect = CGRect(origin: slot.origin, size: CGSize(width: 63, height: 28))
            let control = node.hostedSwitch ?? UISwitch(frame: .zero)
            node.hostedSwitch = control
            for subview in control.subviews { subview.removeFromSuperview() }
            control.isOn = value
            control.isEnabled = environment.isEnabled
            nashiConfigureHostedSwitch(control)
            // A write before the first frame is shown, as in onAppear, is not a change of the switch.
            let mountRender = node.switchMountRender ?? engine.renderCount
            node.switchMountRender = mountRender
            if let previous = node.previousSwitchValue, previous != value, mountRender != engine.renderCount {
                node.switchHasChanged = true
            }
            node.previousSwitchValue = value
            let bounds = CGRect(origin: .zero, size: controlRect.size)
            let dark = environment.colorScheme == .dark
            let gray = dark ? environment.resolved(.tertiaryLabel)
                : UIColor(red: 60.0 / 255, green: 60.0 / 255, blue: 67.0 / 255, alpha: 76.0 / 255)
            let green = environment.tinted(or: dark ? environment.resolved(.systemGreen)
                : UIColor(red: 52.0 / 255, green: 199.0 / 255, blue: 89.0 / 255, alpha: 1))
            _ = formPart(in: control, frame: bounds, color: gray, radius: 14)
            let overlay = formPart(in: control, frame: bounds, color: value && !node.switchHasChanged ? green : nil, radius: 14)
            let fill = UIImageView(frame: CGRect(x: value ? 0 : -9 * bounds.width, y: 0, width: 10 * bounds.width, height: 31))
            fill.isHidden = !node.switchHasChanged
            overlay.addSubview(fill)
            if value && node.switchHasChanged { drawTurnedOnTrack(green, in: overlay) }
            let symbols = formPart(in: overlay, frame: bounds)
            let off = UIImageView(frame: CGRect(x: 48, y: 14, width: 0, height: 0))
            off.tintColor = UIColor(white: 0.7, alpha: 1)
            off.alpha = value ? 0 : 1
            symbols.addSubview(off)
            let on = UIImageView(frame: CGRect(x: 15, y: 14, width: 0, height: 0))
            on.tintColor = .white
            on.alpha = value ? 1 : 0
            symbols.addSubview(on)
            formThumb(in: control, frame: CGRect(origin: CGPoint(x: value ? 24 : 2, y: 2), size: FormThumbLook.size),
                      tint: value ? green : gray, drawn: true)
            engine.drawControl(control, in: slot, overhang: CGSize(width: 2, height: 0))
            // The switch reports no tint of its own; the view around it holds the tint (SwiftUI/Tint/toggle_track_at_rest).
            if let container = control.superview { applyTint(environment.tintColor, to: container) }
            if control.isEnabled {
                engine.tapRegions.append(.init(node: ObjectIdentifier(node), rect: controlRect, count: 1, action: .button {
                    isOn.wrappedValue.toggle()
                    engine.invalidate()
                }))
            }
            return engine.accessibility.toggle(control, isOn: value, enabled: environment.isEnabled, in: rect) { label.render(in: labelRect) }
        })
    }
}

internal struct FormDragRegion {
    let thumb: CGRect
    /// The value when the finger came down, as a part of the range, and the finger's way over all of it.
    let fraction: CGFloat
    let width: CGFloat
    let editing: (Bool) -> Void
    let write: (CGFloat) -> Void
}

extension Slider: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let fraction = EvaluationContext.evaluate(on: node) { readFraction() }
        // A list's row, unlike a form's, is no higher for a slider than for a line of text: the slider asks for what
        // the row leaves between its insets and draws about the middle of it (FormControls memo, "A slider in a list row").
        let inListRow = engine.isBuildingList && !environment[FormRowKey.self] && !environment[ListHeaderKey.self]
        return ViewLayout(count: 1, sizing: { CGSize(width: formWidth($0.width, ideal: 0), height: inListRow ? 22 : 31) }, draw: { placed, _ in
            guard !HiddenLayout.active else { return [:] }
            let rect = inListRow ? CGRect(x: placed.minX, y: placed.midY - 15.5, width: placed.width, height: 31) : placed
            let slider = node.hostedSlider ?? UISlider(frame: .zero)
            node.hostedSlider = slider
            slider.isDrivenByHost = true
            for subview in slider.subviews { subview.removeFromSuperview() }
            slider.value = Float(fraction)
            // docs/spec/UIKit/AccessibilityBasics.md, D2: the hosted slider is no element.
            slider.isAccessibilityElement = false
            slider.tintColor = environment.tintColor
            engine.drawControl(slider, in: rect)
            engine.accessibility.slider(slider, enabled: environment.isEnabled, in: rect)
            // The 37-point thumb keeps its size in a narrower slider: its travel is then negative.
            let size = FormThumbLook.size
            let inset = size.width / 2
            let offset = (rect.width - 2 * inset) * fraction
            let thumb = CGRect(origin: CGPoint(x: rect.minX + offset, y: rect.midY - size.height / 2), size: size)
            _ = formPart(in: slider, frame: CGRect(x: 0, y: 21.5, width: rect.width, height: 3))
            let radius: CGFloat = rect.width > 0 ? 3 : 0
            let track = formPart(in: slider, frame: CGRect(x: 0, y: 12.5, width: rect.width, height: 6), radius: radius)
            _ = formPart(in: track, frame: track.bounds, color: environment.colorScheme == .dark
                ? UIColor(white: 1, alpha: 0.1) : UIColor(white: 0, alpha: 0.1))
            // The filled part ends at the thumb's center, but is empty at the minimum and whole at the maximum.
            // In a slider without width it is as high as the value (FormControls slider_narrower_than_thumb).
            let filled = rect.width == 0 || fraction == 0 ? 0 : fraction == 1 ? rect.width : max(0, inset + offset)
            let filledHeight = rect.width > 0 ? 6 : 6 * fraction
            _ = formPart(in: track, frame: CGRect(x: 0, y: 6 - filledHeight, width: filled, height: filledHeight), color: environment.tinted(or:
                environment.colorScheme == .dark ? environment.resolved(.tintColor) : slider.tintColor), radius: radius)
            formThumb(in: slider, frame: CGRect(origin: CGPoint(x: offset.rounded(), y: 4), size: size),
                      drawn: true)
            engine.dragRegions.append(FormDragRegion(thumb: thumb, fraction: fraction, width: rect.width,
                                                     editing: editing, write: { moved in
                writeFraction(min(1, max(0, moved)))
                engine.invalidate()
            }))
            return [:]
        })
    }
}

extension Picker: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        guard environment[SegmentedPickerStyleKey.self] else { nashiUnimplemented("Picker.body") }
        let built = engine.build(content, node: node.child(0), environment: environment.outsideTabContent, revision: revision)
        // A view without a title, a label or a symbol among them, would be left out of the segments.
        guard (built.members ?? [built]).allSatisfy({ $0.count == 0 || !$0.options.isEmpty }) else {
            nashiUnimplemented("Picker segment other than Text")
        }
        let options = built.options
        let selectedValue = EvaluationContext.evaluate(on: node) { selection.wrappedValue }
        let tags = options.map { option -> SelectionValue? in
            guard let tag = option.tag else { return nil }
            if type(of: tag) == SelectionValue.self { return tag as? SelectionValue }
            guard option.includeOptional, let optional = SelectionValue.self as? any PickerOptional.Type,
                  type(of: tag) == optional.wrappedType else { return nil }
            return tag as? SelectionValue
        }
        let selected = tags.firstIndex { $0 == selectedValue } ?? -1
        let font = Font.footnote.resolved()
        let titleWidth = options.map { option in
            Text.measure(option.title, font: font.font, face: font.face,
                         proposal: CGSize(width: CGFloat.nan, height: CGFloat.nan), alignment: .center,
                         direction: environment.layoutDirection).width
        }.max() ?? 0
        // FormControls P1: all segments share an ideal width; short titles have a minimum.
        let ideal = max(32, (titleWidth + 20).rounded(.up))
        // SwiftUI/FormControls/control_size_picker.
        let height: CGFloat = switch environment.controlSize {
        case .mini, .small, .regular: 31
        case .large, .extraLarge: 48
        }
        return ViewLayout(count: 1, sizing: { CGSize(width: formWidth($0.width, ideal: ideal * CGFloat(options.count)), height: height) }, draw: { rect, _ in
            guard !HiddenLayout.active else { return [:] }
            engine.accessibility.picker(in: rect)
            let control = node.hostedSegments ?? UISegmentedControl(frame: .zero)
            node.hostedSegments = control
            for subview in control.subviews { subview.removeFromSuperview() }
            // The layer the titles and capsules were drawn in.
            for layer in control.layer.sublayers ?? [] { layer.removeFromSuperlayer() }
            let width = options.isEmpty ? 0 : rect.width / CGFloat(options.count)
            let segments = options.indices.map { index in
                let left = (CGFloat(index) * width).rounded(.down)
                let right = index == options.count - 1 ? rect.width : (CGFloat(index + 1) * width).rounded(.down)
                return CGRect(x: left, y: 0, width: right - left, height: height + 1)
            }
            nashiSetSegments(control, options.map(\.title), segments)
            control.selectedSegmentIndex = selected
            control.layer.cornerRadius = (height + 1) / 2
            control.tintColor = environment.tintColor
            // The native control is one point taller than the SwiftUI layout slot.
            engine.drawControl(control, in: rect, overhang: CGSize(width: 0, height: 1))
            _ = formPart(in: control, frame: control.bounds, radius: .nan)
            guard !options.isEmpty else { return [:] }
            var selectedFrame: CGRect?
            for index in options.indices {
                let frame = segments[index]
                let image = UIImageView(frame: frame)
                control.addSubview(image)
                let separator = UIImageView(frame: CGRect(x: frame.width, y: 0, width: 0, height: frame.height))
                separator.alpha = index == options.count - 1 ? 0 : 1
                image.addSubview(separator)
                separator.addSubview(UIImageView(frame: separator.bounds))
                // A segment narrower than both margins is marked whole (FormControls picker_narrower_than_segments).
                if index == selected {
                    let inner = frame.insetBy(dx: 2, dy: 2)
                    selectedFrame = inner.isNull ? frame : inner
                }
                let segment = frame.offsetBy(dx: rect.minX, dy: rect.minY)
                engine.tapRegions.append(.init(node: ObjectIdentifier(node.child(index + 1)), rect: segment, count: 1, action: .button {
                    guard let tag = tags[index], tag != selection.wrappedValue else { return }
                    selection.wrappedValue = tag
                    engine.invalidate()
                }))
            }
            let overlay = formPart(in: control, frame: control.bounds)
            if let selectedFrame { formThumb(in: overlay, frame: selectedFrame) }
            _ = formPart(in: overlay, frame: overlay.bounds)
            nashiDrawSegments(control, dark: environment.colorScheme == .dark)
            return [:]
        })
    }
}
