// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

internal enum SearchActiveKey: EnvironmentKey {
    static var defaultValue: Bool { false }
}

internal enum SearchSessionKey: EnvironmentKey {
    static var defaultValue: SearchSession? { nil }
}

internal enum SearchPresentationRevisionKey: EnvironmentKey {
    static var defaultValue: Int { 0 }
}

@MainActor internal final class SearchSession {
    weak var node: ViewNode?
    private weak var field: NavigationSearchFieldContent?
    private var presentedQuery: String?
    private var hasDismissActionReader = false
    private(set) var presentationRevision = 0
    var binding: Binding<String>
    private(set) var active = false
    // Set while a pushed screen covers the presented search and has taken its focus.
    var isSuspended = false

    init(node: ViewNode, binding: Binding<String>) {
        self.node = node
        self.binding = binding
    }

    // An environment property can be captured by a closure without reading
    // its wrapped value during body evaluation.
    func observeDismissAction() { hasDismissActionReader = true }

    func present(field: NavigationSearchFieldContent, query: String) {
        if self.field !== field {
            self.field = field
            presentedQuery = hasDismissActionReader ? nil : query
        } else {
            guard presentedQuery != query else { return }
            presentedQuery = query
        }
        // Attachment and query presentation each refresh the dismissal action.
        presentationRevision += 1
        if hasDismissActionReader { node?.invalidate() }
    }

    func setActive(_ value: Bool) {
        guard active != value else { return }
        active = value
        node?.invalidate()
    }

    func dismiss() {
        isSuspended = false
        guard active || !binding.wrappedValue.isEmpty else { return }
        if let field, field.session === self, field.isFirstResponder { _ = field.resignFirstResponder() }
        setActive(false)
        if !binding.wrappedValue.isEmpty { binding.wrappedValue = "" }
    }
}

internal struct SearchConfiguration {
    let text: Binding<String>
    let prompt: String
    let session: SearchSession
    let tint: UIColor?
}

internal enum SearchConfigurationKey: EnvironmentKey {
    static var defaultValue: SearchConfiguration? { nil }
}

internal nonisolated struct SearchableView<Content: View>: View, LayoutView {
    let content: Content
    let text: Binding<String>
    let prompt: Text?
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let session = node.searchSession ?? SearchSession(node: node, binding: text)
        node.searchSession = session
        session.binding = text
        let configuration = SearchConfiguration(text: text, prompt: prompt?.resolvedContent(in: environment) ?? "Search", session: session, tint: environment.tintColor)
        var environment = environment
        environment[SearchConfigurationKey.self] = configuration
        environment[SearchSessionKey.self] = session
        environment[SearchPresentationRevisionKey.self] = session.presentationRevision
        environment[SearchActiveKey.self] = session.active
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        if engine.navigationScreen?.search == nil { engine.navigationScreen?.search = configuration }
        return child
    }
}

@MainActor internal final class NavigationSearchFieldContent: UISearchTextField {
    weak var session: SearchSession?

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !touches.isEmpty { _ = becomeFirstResponder() }
    }

    override func becomeFirstResponder() -> Bool {
        let focused = super.becomeFirstResponder()
        if focused { session?.setActive(true) }
        return focused
    }

    override func resignFirstResponder() -> Bool {
        let resigned = super.resignFirstResponder()
        if resigned, session?.isSuspended != true { session?.setActive(false) }
        return resigned
    }

    override func insertText(_ text: String) {
        super.insertText(text)
        publishEdit()
    }

    override func deleteBackward() {
        super.deleteBackward()
        publishEdit()
    }

    private func publishEdit() {
        guard let session, let text, text != session.binding.wrappedValue else { return }
        session.binding.wrappedValue = text
    }
}
@MainActor internal final class NavigationSearchRegion: UIView {
    let capsule = NavigationSearchView(frame: .zero)
    private var closeButton: NavigationSearchCloseButton?
    private var offscreenBar: NavigationSearchOffscreenBar?

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(capsule)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchRegion.init(coder:)") }

    // A push takes the field off screen without ending its presented search.
    func suspend(covered: [SearchSession]) {
        capsule.suspend(covered: covered)
    }

    func resume() {
        capsule.resume()
    }

    func configure(_ search: SearchConfiguration, turnsCompact: Bool) {
        let presented = search.session.active
        let margin = presented ? NavigationSearchView.presentedMargin : NavigationSearchView.edgeMargin
        let closeSpan = presented ? NavigationSearchView.presentedMargin + NavigationSearchView.height : 0
        capsule.frame = CGRect(x: margin, y: NavigationSearchView.topMargin,
                               width: max(0, bounds.width - 2 * margin - closeSpan), height: NavigationSearchView.height)
        capsule.configure(search, turnsCompact: turnsCompact)
        guard presented else {
            closeButton?.superview?.removeFromSuperview()
            closeButton = nil
            offscreenBar?.removeFromSuperview()
            offscreenBar = nil
            return
        }
        // The recorded presented tree keeps a hidden bar with one button below the screen.
        if offscreenBar == nil {
            let bar = NavigationSearchOffscreenBar(frame: .zero)
            insertSubview(bar, at: 0)
            offscreenBar = bar
        }
        offscreenBar?.frame = CGRect(x: 16, y: bounds.height, width: max(0, bounds.width - 32), height: 54)
        offscreenBar?.button.frame = CGRect(x: max(0, bounds.width - 32) - 45, y: 5, width: 45, height: 45)
        if closeButton == nil {
            let circle = NavigationSearchCloseCapsule(frame: .zero)
            circle.layer.cornerRadius = NavigationSearchView.height / 2
            nashiSetLayerMaterialEdge(circle.layer)
            let button = NavigationSearchCloseButton(frame: CGRect(x: 5, y: 5, width: 38, height: 38))
            circle.addSubview(button)
            addSubview(circle)
            closeButton = button
        }
        let dark = traitCollection.userInterfaceStyle == .dark
        closeButton?.superview?.backgroundColor = dark
            ? UIColor(white: 25.0 / 255, alpha: 1) : .white
        closeButton?.draw(dark: dark)
        closeButton?.session = search.session
        closeButton?.superview?.frame = CGRect(x: bounds.width - NavigationSearchView.presentedMargin - NavigationSearchView.height,
                                               y: NavigationSearchView.topMargin,
                                               width: NavigationSearchView.height, height: NavigationSearchView.height)
    }
}

@MainActor private final class NavigationSearchOffscreenBar: UIView {
    let button = UIView(frame: .zero)

    override init(frame: CGRect) {
        super.init(frame: frame)
        isHidden = true
        // The recorded image has its layer position at half its size but its frame elsewhere (memo P5).
        let image = UIImageView(frame: .zero)
        image.layer.anchorPoint = CGPoint(x: -CGFloat(1) / 134, y: -CGFloat(1) / 18)
        image.frame = CGRect(x: CGFloat(34) / 3, y: CGFloat(35) / 3, width: CGFloat(67) / 3, height: 21)
        button.addSubview(image)
        addSubview(button)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchOffscreenBar.init(coder:)") }
}

@MainActor private final class NavigationSearchCloseCapsule: UIView {}

// One end of a collapsed selection: a bar and its knob, both hidden.
@MainActor private final class NavigationSearchSelectionHandle: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isHidden = true
        let color = UIColor(red: 20 / 255, green: 111 / 255, blue: 225 / 255, alpha: 1)
        let bar = UIView(frame: CGRect(x: 0, y: 0, width: 2, height: 0))
        let knob = UIView(frame: CGRect(x: -7.25, y: -13.5, width: 16.5, height: 16.5))
        knob.layer.cornerRadius = 8.25
        for view in [bar, knob] {
            view.backgroundColor = color
            view.tintColor = color
            addSubview(view)
        }
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchSelectionHandle.init(coder:)") }
}

@MainActor internal final class NavigationSearchCloseButton: UIView {
    weak var session: SearchSession?
    private let imageView = UIImageView(frame: CGRect(x: CGFloat(23) / 3, y: CGFloat(26) / 3,
                                                      width: CGFloat(68) / 3, height: CGFloat(64) / 3))

    override init(frame: CGRect) {
        super.init(frame: frame)
        imageView.isUserInteractionEnabled = false
        addSubview(imageView)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchCloseButton.init(coder:)") }

    private var drawnDark: Bool?
    func draw(dark: Bool) {
        guard drawnDark != dark else { return }
        drawnDark = dark
        imageView.image = Self.closeImage(color: dark ? .white : .black)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !touches.isEmpty { session?.dismiss() }
    }

    // The set's cross where the recorded image showed its ink, in a box 14 points square.
    private static func closeImage(color: UIColor) -> UIImage? {
        SystemIcon.image(named: "xmark", weight: .regular, size: CGSize(width: CGFloat(68) / 3, height: CGFloat(64) / 3),
                         fitting: CGRect(x: 4, y: CGFloat(13) / 3, width: 14, height: 14),
                         color: color.cgColor, scale: 3)
    }
}

// What a focused search field adds: the insertion point, the two ends of a collapsed selection
// and an empty anchor below the insertion point (docs/spec/SwiftUI/Searchable.md, "Presented search").
// It is the second, private scroll view of a presented search (SwiftUI/List/searchable_second_scroll_class).
@MainActor private final class NavigationSearchEditingView: UIScrollView {
    private let caret = UIView(frame: .zero)
    private let handles = [NavigationSearchSelectionHandle(frame: .zero), NavigationSearchSelectionHandle(frame: .zero)]
    private let anchor = UIView(frame: .zero)

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        clipsToBounds = false
        contentInsetAdjustmentBehavior = .never
        paintCaret(nil)
        addSubview(caret)
        for handle in handles { addSubview(handle) }
        let hidden = UIView(frame: .zero)
        hidden.isHidden = true
        anchor.addSubview(hidden)
        addSubview(anchor)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchEditingView.init(coder:)") }

    func paintCaret(_ tint: UIColor?) {
        caret.backgroundColor = tint ?? UIColor(red: 0, green: 136 / 255, blue: 1, alpha: 1)
    }

    func place(textStart: CGFloat, textWidth: CGFloat) {
        let end = textStart + textWidth
        caret.frame = CGRect(x: end, y: 8, width: 2, height: 22)
        for handle in handles { handle.frame = CGRect(x: textStart, y: 0, width: 0, height: 0) }
        anchor.frame = CGRect(x: end + 1, y: 33, width: 0, height: 0)
    }
}

@MainActor private final class NavigationSearchClearAccessory: UIView {
    let imageView = UIImageView(frame: .zero)

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(imageView)
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchClearAccessory.init(coder:)") }
}

@MainActor internal final class NavigationSearchView: UIView {
    static let height: CGFloat = 48
    static let edgeMargin: CGFloat = 28
    static let topMargin: CGFloat = 10
    static let additionalInset: CGFloat = 52
    static let presentedMargin: CGFloat = 12
    // The capsule and the gap between it and the keyboard under a presented search.
    static let presentedSpan: CGFloat = height + presentedMargin
    private static let textStart: CGFloat = 124 / 3

    private let field = NavigationSearchFieldContent(frame: .zero)
    private let icon = UIImageView(frame: .zero)
    private let label = nashiMakeSearchLabel(.zero)
    private var fill: CALayer?
    private var paintedTint: UIColor?
    private var clearAccessory: NavigationSearchClearAccessory?
    private var previousQuery: String?
    private var usesCompactMagnifier = false
    private var editing: NavigationSearchEditingView?

    override init(frame: CGRect) {
        super.init(frame: frame)
        nashiSetFieldContentHosted(field)
        addSubview(field)
        field.addSubview(icon)
        field.addSubview(label)
        icon.isUserInteractionEnabled = false
        label.isUserInteractionEnabled = false
        icon.tintColor = .black
        label.font = .systemFont(ofSize: 17)
    }

    required init?(coder: NSCoder) { nashiUnimplemented("NavigationSearchView.init(coder:)") }

    func suspend(covered: [SearchSession]) {
        guard let session = field.session, field.isFirstResponder,
              covered.contains(where: { $0 === session }) else { return }
        session.isSuspended = true
        _ = field.resignFirstResponder()
    }

    func resume() {
        guard window != nil, let session = field.session, session.isSuspended else { return }
        session.isSuspended = false
        // The returning field holds its clear button below its other contents, as a new field does.
        if let clearAccessory { field.insertSubview(clearAccessory, at: 0) }
        if !field.becomeFirstResponder() { session.setActive(false) }
    }

    func configure(_ search: SearchConfiguration, turnsCompact: Bool) {
        let value = search.text.wrappedValue
        if field.session !== search.session {
            clearAccessory?.removeFromSuperview()
            clearAccessory = nil
            previousQuery = nil
            usesCompactMagnifier = false
        } else if turnsCompact {
            useCompactMagnifier()
        }
        field.session = search.session
        search.session.present(field: field, query: value)
        if field.text != value { field.text = value }
        field.placeholder = search.prompt.isEmpty ? nil : search.prompt
        label.text = value.isEmpty ? search.prompt : value
        nashiSetSearchLabelShowsQuery(label, !value.isEmpty)
        fill?.removeFromSuperlayer()
        let dark = traitCollection.userInterfaceStyle == .dark
        let shape = nashiMakeBarShapeLayer(bounds, dark: dark)
        layer.insertSublayer(shape, at: 0)
        fill = shape
        field.frame = bounds.insetBy(dx: 5, dy: 5)
        // The compact accessories also follow the first change of the query and a presented search.
        if search.session.active || previousQuery.map({ $0 != value }) == true { usesCompactMagnifier = true }
        layoutMagnifier()
        if !value.isEmpty, clearAccessory == nil {
            let accessory = NavigationSearchClearAccessory(frame: .zero)
            let size = previousQuery == nil ? CGSize(width: 20, height: 20) : CGSize(width: CGFloat(59) / 3, height: 19)
            accessory.imageView.image = Self.clearImage(size: size)
            accessory.frame.size = size
            accessory.imageView.frame = CGRect(origin: .zero, size: size)
            if previousQuery == nil { field.insertSubview(accessory, at: 0) }
            else { field.addSubview(accessory) }
            clearAccessory = accessory
        }
        if let accessory = clearAccessory {
            let size = accessory.bounds.size
            accessory.frame.origin = CGPoint(x: max(0, field.bounds.width - CGFloat(103) / 3),
                                             y: size.height == 20 ? CGFloat(26) / 3 : CGFloat(29) / 3)
        }
        previousQuery = value
        let scale = UIScreen.main.scale
        let measured = ((label.text ?? "") as NSString).size(withAttributes: [.font: label.font!])
        let trailing = clearAccessory?.frame.minX ?? field.bounds.width
        let width = min(max(0, trailing - 42), ceil(measured.width * scale) / scale)
        label.frame = CGRect(x: 42, y: 9, width: width, height: 61 / 3)
        configureEditing(presented: search.session.active, value: value)
        tintColor = search.tint
        editing?.paintCaret(search.tint)
    }

    private func configureEditing(presented: Bool, value: String) {
        guard presented else {
            editing?.removeFromSuperview()
            editing = nil
            return
        }
        let view = editing ?? NavigationSearchEditingView(frame: .zero)
        editing = view
        if view.superview !== field, let index = field.subviews.firstIndex(of: label) {
            field.insertSubview(view, at: index + 1)
        }
        view.frame = field.bounds
        let scale = UIScreen.main.scale
        let measured = (value as NSString).size(withAttributes: [.font: label.font!]).width
        view.place(textStart: Self.textStart, textWidth: (measured * scale).rounded() / scale)
    }

    func useCompactMagnifier() {
        usesCompactMagnifier = true
        layoutMagnifier()
    }

    private func layoutMagnifier() {
        // The field's own black would not show on the dark fill; any other tint is painted as it is.
        let tint: UIColor = traitCollection.userInterfaceStyle == .dark && icon.tintColor == .black ? .white : icon.tintColor
        if paintedTint != tint {
            paintedTint = tint
            icon.image = Self.magnifierImage(tint: tint)
        }
        icon.frame = usesCompactMagnifier
            ? CGRect(x: 13, y: CGFloat(28) / 3, width: CGFloat(61) / 3, height: CGFloat(56) / 3)
            : CGRect(x: 13, y: 9, width: CGFloat(62) / 3, height: CGFloat(58) / 3)
    }

    // The set's filled circle with a cross cut out of it, as large as the image view allows.
    private static func clearImage(size: CGSize) -> UIImage? {
        SystemIcon.image(named: "xmark.circle.fill", weight: .regular, size: size,
                         fitting: CGRect(origin: .zero, size: size),
                         color: UIColor(white: 0.55, alpha: 1).cgColor, scale: 3)
    }

    // The set's magnifying glass, thin, as large as the image view's larger recorded box allows.
    private static func magnifierImage(tint: UIColor) -> UIImage? {
        let size = CGSize(width: CGFloat(62) / 3, height: CGFloat(58) / 3)
        return SystemIcon.image(named: "magnifyingglass", weight: .light, size: size,
                                fitting: CGRect(origin: .zero, size: size), color: tint.cgColor, scale: 3)
    }
}
