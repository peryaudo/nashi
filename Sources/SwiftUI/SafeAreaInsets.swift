// SPDX-License-Identifier: Apache-2.0

// Content inset into the safe area and added safe-area padding: docs/spec/SwiftUI/SafeAreaInsets.md.

import UIKit
internal import NashiRuntime

// MARK: - Edges

@frozen public enum HorizontalEdge: Int8, BitwiseCopyable, Equatable, Hashable, Sendable, CaseIterable, Codable {
    case leading, trailing

    @frozen public struct Set: BitwiseCopyable, Equatable, Sendable, OptionSet {
        public typealias RawValue = Int8
        public let rawValue: Int8
        public init(rawValue: Int8) { self.rawValue = rawValue }
        public init(_ edge: HorizontalEdge) { rawValue = 1 << edge.rawValue }
        public static var leading: HorizontalEdge.Set { HorizontalEdge.Set(.leading) }
        public static var trailing: HorizontalEdge.Set { HorizontalEdge.Set(.trailing) }
        public static var all: HorizontalEdge.Set { [.leading, .trailing] }
    }
}

// MARK: - Modifiers

public extension View {
    nonisolated func safeAreaInset<V>(edge: VerticalEdge, alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> V) -> some View where V : View {
        SafeAreaInsetView(content: self, inset: content(), edge: edge == .top ? .top : .bottom,
                          alignment: Alignment(horizontal: alignment, vertical: .center), spacing: spacing)
    }
    nonisolated func safeAreaInset<V>(edge: HorizontalEdge, alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> V) -> some View where V : View {
        SafeAreaInsetView(content: self, inset: content(), edge: edge == .leading ? .leading : .trailing,
                          alignment: Alignment(horizontal: .center, vertical: alignment), spacing: spacing)
    }
    nonisolated func safeAreaPadding(_ insets: EdgeInsets) -> some View { SafeAreaPaddingView(content: self, insets: insets) }
    nonisolated func safeAreaPadding(_ edges: Edge.Set = .all, _ length: CGFloat? = nil) -> some View {
        // The amount without a length: SwiftUI/SafeAreaInsets/padding_default_amount.
        let amount = length ?? 16
        return SafeAreaPaddingView(content: self, insets: EdgeInsets(
            top: edges.contains(.top) ? amount : 0, leading: edges.contains(.leading) ? amount : 0,
            bottom: edges.contains(.bottom) ? amount : 0, trailing: edges.contains(.trailing) ? amount : 0))
    }
    nonisolated func safeAreaPadding(_ length: CGFloat) -> some View { safeAreaPadding(.all, length) }
}

// MARK: - Added areas

extension ViewEngine {
    /// Draws into `rect` less `added`, with `added` part of the safe area of what is drawn.
    func drawAdding(_ added: UIEdgeInsets, to rect: CGRect, _ draw: (CGRect) -> Preferences) -> Preferences {
        let inner = CGRect(x: rect.minX + added.left, y: rect.minY + added.top,
                           width: max(0, rect.width - added.left - added.right),
                           height: max(0, rect.height - added.top - added.bottom))
        guard let host, host.window != nil || detachedSheetInsets != nil else { return draw(inner) }
        let area = safeArea(of: host)
        let outer = area.edgeInsets(of: rect)
        let covered = area.keyboard > area.container.bottom && outer.bottom == area.keyboard
        let previous = addedArea
        addedArea = SafeArea(
            frame: CGRect(x: rect.minX - outer.left, y: rect.minY - outer.top,
                          width: rect.width + outer.left + outer.right, height: rect.height + outer.top + outer.bottom),
            container: UIEdgeInsets(top: outer.top + added.top, left: outer.left + added.left,
                                    bottom: (covered ? area.container.bottom : outer.bottom) + added.bottom,
                                    right: outer.right + added.right),
            keyboard: covered ? outer.bottom + added.bottom : 0)
        defer { addedArea = previous }
        return draw(inner)
    }

    /// How far a list in `rect` reaches sideways: over the added areas it ends at.
    func addedSides(of rect: CGRect) -> UIEdgeInsets {
        guard let area = addedArea else { return .zero }
        let insets = area.edgeInsets(of: rect)
        return UIEdgeInsets(top: 0, left: insets.left, bottom: 0, right: insets.right)
    }
}

/// The one view of a modified view or of inset content; what several would do is not recorded.
private func single(_ layout: ViewLayout, _ api: String) -> ViewLayout {
    if let members = layout.members, members.count > 1 { nashiUnimplemented("\(api) of several views") }
    return layout
}

private func offered(_ offer: CGFloat, less amount: CGFloat) -> CGFloat {
    offer.isNaN ? offer : max(0, offer - amount)
}

private nonisolated struct SafeAreaPaddingView<Content: View>: View, LayoutView {
    let content: Content
    let insets: EdgeInsets
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = single(engine.build(content, node: node.child(0), environment: environment, revision: revision),
                           "View.safeAreaPadding(_:)")
        // A negative length adds nothing (SwiftUI/SafeAreaInsets/padding_accumulates_with_device).
        func amount(_ length: CGFloat) -> CGFloat {
            guard length.isFinite else { nashiUnimplemented("View.safeAreaPadding(_:) with a length that is not finite") }
            return max(0, length)
        }
        let rightToLeft = environment.layoutDirection == .rightToLeft
        let leading = amount(insets.leading), trailing = amount(insets.trailing)
        let added = UIEdgeInsets(top: amount(insets.top), left: rightToLeft ? trailing : leading,
                                 bottom: amount(insets.bottom), right: rightToLeft ? leading : trailing)
        let horizontal = added.left + added.right, vertical = added.top + added.bottom
        return ViewLayout(count: child.count, sizing: { offer in
            let size = child.size(CGSize(width: offered(offer.width, less: horizontal), height: offered(offer.height, less: vertical)))
            return CGSize(width: size.width + horizontal, height: size.height + vertical)
        }, draw: { rect, proposal in
            engine.drawAdding(added, to: rect) { inner in
                child.render(in: inner, proposal: CGSize(width: offered(proposal.width, less: horizontal),
                                                         height: offered(proposal.height, less: vertical)))
            }
        }).withBaselines(of: child) {
            CGRect(x: added.left, y: added.top, width: max(0, $0.width - horizontal), height: max(0, $0.height - vertical))
        }.keepingListTraits(of: child)
    }
}

private nonisolated struct SafeAreaInsetView<Content: View, Inset: View>: View, LayoutView {
    let content: Content
    let inset: Inset
    let edge: Edge
    let alignment: Alignment
    let spacing: CGFloat?
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let api = "View.safeAreaInset(edge:alignment:spacing:content:)"
        if let spacing, !spacing.isFinite { nashiUnimplemented("\(api) with a spacing that is not finite") }
        let child = single(engine.build(content, node: node.child(0), environment: environment, revision: revision), api)
        let bar = single(EvaluationContext.overlaysContent.withValue(true) {
            stackAxis.$value.withValue(nil) {
                engine.build(inset, node: node.child(1), environment: environment, revision: revision)
            }
        }, api)
        // A written `EmptyView` takes what it is offered; content that comes to no view takes nothing
        // (SwiftUI/SafeAreaInsets/inset_empty_content).
        let empty = Inset.self == EmptyView.self
        let vertical = edge == .top || edge == .bottom
        let before = edge == .top || edge == .leading
        let gap = spacing ?? (bar.count == 0 && !empty ? 0
            : defaultStackGap(before ? bar : child, before ? child : bar, axis: !vertical))
        func along(_ size: CGSize) -> CGFloat { vertical ? size.height : size.width }
        func across(_ size: CGSize) -> CGFloat { vertical ? size.width : size.height }
        func make(_ along: CGFloat, _ across: CGFloat) -> CGSize {
            vertical ? CGSize(width: across, height: along) : CGSize(width: along, height: across)
        }
        // The inset content is measured first, and the modified view is offered what is left.
        @MainActor func sizes(_ offer: CGSize) -> (bar: CGSize, child: CGSize) {
            let barOffer = make(offered(along(offer), less: max(0, gap)), across(offer))
            let barSize = empty ? CGSize(width: idealDimension(barOffer.width), height: idealDimension(barOffer.height))
                : bar.count == 0 ? .zero : bar.size(barOffer)
            let length = along(offer)
            let left = length.isFinite && length != .greatestFiniteMagnitude ? max(0, length - along(barSize) - gap) : length
            return (barSize, child.size(make(left, across(offer))))
        }
        return ViewLayout(count: child.count, sizing: { offer in
            let measured = sizes(offer)
            return make(max(0, along(measured.child) + along(measured.bar) + gap),
                        max(across(measured.child), across(measured.bar)))
        }, draw: { rect, _ in
            let measured = sizes(rect.size)
            let length = along(measured.bar)
            // Along the edge's axis, what the modified view keeps and what is added to its safe area.
            let taken = min(along(rect.size), length + gap)
            let right = edge == .trailing && environment.layoutDirection == .leftToRight
                || edge == .leading && environment.layoutDirection == .rightToLeft
            var added = UIEdgeInsets.zero
            if edge == .top { added.top = taken }
            else if edge == .bottom { added.bottom = taken }
            else if right { added.right = taken }
            else { added.left = taken }
            var childFrame = CGRect.zero
            var preferences = engine.drawAdding(added, to: rect) { inner in
                childFrame = placed(measured.child, in: inner, alignment: .center, environment: environment)
                return child.render(in: childFrame, proposal: inner.size)
            }
            guard bar.count > 0 else { return preferences }
            // Across the axis the content is aligned to the modified view, not to the space.
            var frame = placed(measured.bar, in: childFrame, alignment: alignment, environment: environment)
            if edge == .top { frame.origin.y = rect.minY }
            else if edge == .bottom { frame.origin.y = rect.maxY - length }
            else if right { frame.origin.x = rect.maxX - length }
            else { frame.origin.x = rect.minX }
            merge(&preferences, bar.render(in: frame))
            return preferences
        }).keepingListTraits(of: child)
    }
}
