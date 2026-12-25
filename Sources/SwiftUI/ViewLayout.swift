// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

internal struct PreferenceValue {
    var value: Any
    var individualValues: [Any]? = nil
    let defaultValue: () -> Any
    let reduce: (Any, Any) -> Any
}
internal typealias Preferences = [ObjectIdentifier: PreferenceValue]

// What a bar reads to pad a button through the views and modifiers around it.
internal struct BarButton {
    var isImage: Bool
}

@MainActor internal struct ViewLayout {
    var barButton: BarButton?
    // A bar reads it through the views and modifiers around the hidden view.
    var isHidden = false
    var isImage = false
    // A bar offers such a view that is no button little room.
    var isText = false
    // A hosting controller answers such a view's size in whole points (SwiftUI/TextFields/layout_widths).
    var fitsInWholePoints = false
    var count = 0
    var options: [PickerOption] = []
    var isModifierOutput = false
    var transition: AnyTransition?
    var isScrollingList = false
    /// A button of the automatic style: as a list's row it takes a tap anywhere on the row.
    var fillsListRow = false
    var scrollTag: ScrollTag?
    var sizing: ((CGSize) -> CGSize)? = nil
    var members: [ViewLayout]? = nil
    var listEntries: [ListEntry]? = nil
    var rowIdentity: ObjectIdentifier? = nil
    var deferredRow: ListDeferredRow? = nil
    var listTraits = ListRowTraits()
    var spacer = false
    var zeroSpacingEdges: Edge.Set = []
    var textSpacing: TextSpacing? = nil
    var hitShape: ((CGRect) -> Path)? = nil
    var hitEvenOdd = false
    var traits = EffectTraits()
    func size(_ offer: CGSize) -> CGSize {
        if let sizing { return sizing(offer) }
        if count == 0 { return .zero }
        return CGSize(width: idealDimension(offer.width), height: idealDimension(offer.height))
    }
    var rows: [ListEntry] { listEntries ?? (members?.flatMap(\.rows) ?? (count == 0 ? [] : [.row(self)])) }
    var measurementCount: Int { measuredLeaves ?? count }
    var minimumHeight: CGFloat { minimum ?? CGFloat(max(0, measurementCount - 1)) * 8 }
    var idealHeight: CGFloat { ideal ?? CGFloat(max(1, measurementCount)) * 10 + minimumHeight }
    var measuredLeaves: Int? = nil
    var minimum: CGFloat? = nil
    var ideal: CGFloat? = nil
    /// Draws in a rect. The second argument is the proposal the rect answers, which a stack
    /// keeps across the axis when a rigid child makes it larger than that proposal.
    var draw: @MainActor (CGRect, CGSize) -> Preferences = { _, _ in [:] }
    var finish: @MainActor (Preferences) -> Preferences = { $0 }
    var baselines: (@MainActor (CGSize) -> TextBaselines?)? = nil

    func render(in rect: CGRect, proposal: CGSize? = nil) -> Preferences {
        finish(draw(rect, proposal ?? rect.size))
    }
}

internal func merge(_ target: inout Preferences, _ source: Preferences) {
    for (key, value) in source {
        if var old = target[key] {
            old.value = old.reduce(old.value, value.value)
            old.individualValues = nil
            target[key] = old
        } else {
            var aggregated = value
            aggregated.individualValues = nil
            target[key] = aggregated
        }
    }
}

// A view type in any file of the module takes part by conforming to this protocol
// (SwiftUI's own primitives, and views that stand for a modifier). `engine.build` calls
// `layout` for it: build children with `engine.build` under `node.child(_:)` and return
// a `ViewLayout` whose `sizing` answers a proposal and whose `draw` renders in a rect.
// A container also lists its children through `ContainerView` (ViewNode.swift).
@MainActor internal protocol LayoutView {
    func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout
}

internal protocol InitialInputRefresh {
    var requiresInitialRefresh: Bool { get }
}
