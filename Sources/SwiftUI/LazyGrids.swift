// SPDX-License-Identifier: Apache-2.0

// LazyVGrid, LazyHGrid and GridItem: docs/spec/SwiftUI/LazyGrids.md.

import Foundation
import CoreGraphics
import UIKit
internal import NashiRuntime

public struct GridItem: Equatable, Sendable {
    public enum Size: Equatable, Sendable {
        case fixed(CGFloat)
        case flexible(minimum: CGFloat = 10, maximum: CGFloat = .infinity)
        case adaptive(minimum: CGFloat, maximum: CGFloat = .infinity)
    }

    public var size: GridItem.Size
    public var spacing: CGFloat?
    public var alignment: Alignment?

    public init(_ size: GridItem.Size = .flexible(), spacing: CGFloat? = nil, alignment: Alignment? = nil) {
        self.size = size
        self.spacing = spacing
        self.alignment = alignment
    }
}

public nonisolated struct LazyVGrid<Content> where Content : View {
    internal let columns: [GridItem]
    internal let alignment: HorizontalAlignment
    internal let spacing: CGFloat?
    internal let pinned: PinnedScrollableViews
    internal let content: Content

    public nonisolated init(columns: [GridItem], alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil,
                            pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        self.columns = columns
        self.alignment = alignment
        self.spacing = spacing
        self.pinned = pinnedViews
        self.content = content()
    }
}

extension LazyVGrid: View {
    public typealias Body = Never
}

public nonisolated struct LazyHGrid<Content> where Content : View {
    internal let rows: [GridItem]
    internal let alignment: VerticalAlignment
    internal let spacing: CGFloat?
    internal let pinned: PinnedScrollableViews
    internal let content: Content

    public nonisolated init(rows: [GridItem], alignment: VerticalAlignment = .center, spacing: CGFloat? = nil,
                            pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        self.rows = rows
        self.alignment = alignment
        self.spacing = spacing
        self.pinned = pinnedViews
        self.content = content()
    }
}

extension LazyHGrid: View {
    public typealias Body = Never
}

extension LazyVGrid: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        lazyGridLayout(content, items: columns, horizontal: false,
                       alignment: Alignment(horizontal: alignment, vertical: .center), spacing: spacing, pinned: pinned,
                       engine: engine, node: node, environment: environment, revision: revision)
    }
}

extension LazyHGrid: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if alignment.baseline != .unaligned { nashiUnimplemented("LazyHGrid.init(alignment: .firstTextBaseline)") }
        return lazyGridLayout(content, items: rows, horizontal: true,
                       alignment: Alignment(horizontal: .center, vertical: alignment), spacing: spacing, pinned: pinned,
                       engine: engine, node: node, environment: environment, revision: revision)
    }
}

// MARK: - Cells and sections built when needed

/// Where the walk of a lazy container's content stands.
@MainActor internal struct GridSite {
    let node: ViewNode
    let engine: ViewEngine
    let environment: EnvironmentValues
    let revision: Int
    let ids: [AnyHashable]
    let section: Int?
    let modifiers: [any RowModifier]
}

/// What a grid puts off: each cell of a `ForEach` until it is built, and the elements of a `ForEach` of
/// sections until the grid reaches them.
@MainActor internal final class GridDeferral {
    /// How many sections of such a collection to evaluate.
    let reach: Int
    private(set) var reached = 0
    private(set) var unbuilt = 0
    /// The number of cells up to the end of the last section evaluated.
    private(set) var end = 0
    init(reach: Int) { self.reach = reach }

    /// Takes a collection in place of the walk, and answers whether it did.
    func take(_ view: any View, into list: inout LazyList, at site: GridSite) -> Bool {
        (view as? any DeferrableCollection)?.collect(into: &list, by: self, at: site) ?? false
    }

    fileprivate func enter() -> Bool {
        guard reached < reach else {
            unbuilt += 1
            return false
        }
        reached += 1
        return true
    }
    fileprivate func left(at count: Int) { end = count }
}

@MainActor private protocol DeferrableCollection {
    func collect(into list: inout LazyList, by deferral: GridDeferral, at site: GridSite) -> Bool
}

/// A view that names itself, so that it has to be made to be found.
@MainActor private protocol SelfNamedView {}
extension IdentityView: SelfNamedView {}

@MainActor private protocol GridSection {}
extension Section: GridSection {}

/// A cell that is made when the grid builds it.
private nonisolated struct DeferredCell: View {
    let make: @MainActor () -> any View
    var body: Never { NashiRuntime.nashiUnimplemented("PrimitiveView.body") }
}

extension ForEach: DeferrableCollection where Content: View {
    fileprivate func collect(into list: inout LazyList, by deferral: GridDeferral, at site: GridSite) -> Bool {
        let sections = Content.self is any GridSection.Type && site.section == nil
        if !sections && (isCollection(Content.self) || Content.self is any SelfNamedView.Type) { return false }
        let node = site.node
        if node.dirty || node.inputRevision != site.revision {
            node.dirty = false
            node.inputRevision = site.revision
            node.bodyRevision = site.engine.nextRevision()
        }
        var elements = data
        if constantRange {
            if node.constantRangeData == nil { node.constantRangeData = data }
            elements = node.constantRangeData as! Data
        }
        let owner = closureOwner?.value
        // The closures are made and called on the main actor only.
        nonisolated(unsafe) let collection = self
        for element in elements {
            let key = AnyHashable(element[keyPath: id])
            let child = node.child(key)
            child.scrollIdentifier = key
            nonisolated(unsafe) let element = element
            let make: @MainActor () -> any View = {
                EvaluationContext.deferredOwner.withValue(owner) {
                    EvaluationContext.evaluate(on: child) { collection.content(element) }
                }
            }
            if !sections {
                let modifiers = site.modifiers
                let cell = DeferredCell { modifiers.reversed().reduce(make()) { $1.modifying($0) } }
                list.items.append(LazyItem(view: cell, node: child, revision: node.bodyRevision, ids: site.ids + [key],
                                           role: .row, section: site.section))
            } else if deferral.enter() {
                list.collect(make(), node: child, engine: site.engine, environment: site.environment,
                             revision: node.bodyRevision, ids: site.ids + [key], role: .row, section: nil,
                             modifiers: site.modifiers)
                deferral.left(at: list.items.count)
            }
        }
        return true
    }
}

/// Has the grids under a scroll view evaluate every section, so that `scrollTo` can find a view in one
/// they have not reached; answers whether one had such a section.
@MainActor internal func revealGridSections(under node: ViewNode) -> Bool {
    var found = false
    if let state = node.updateValue as? GridState, state.unbuilt > 0 {
        state.reach = .max
        found = true
    }
    for child in node.orderedChildren where revealGridSections(under: child) { found = true }
    return found
}

// MARK: - Tracks

/// A column of a vertical grid, or a row of a horizontal one.
private struct Track {
    var length: CGFloat
    var spacing: CGFloat
    var alignment: Alignment?
}

private let defaultTrackSpacing: CGFloat = 8
private let trackLimit: CGFloat = 10_000

private func requireLengths(_ items: [GridItem]) {
    for item in items {
        if let spacing = item.spacing, !spacing.isFinite { nashiUnimplemented("GridItem.spacing that is not finite") }
        switch item.size {
        case let .fixed(length):
            if !(length.isFinite && length >= 0) { nashiUnimplemented("GridItem.Size.fixed with a negative or non-finite length") }
        case let .flexible(minimum, maximum), let .adaptive(minimum, maximum):
            if !(minimum.isFinite && minimum >= 0) { nashiUnimplemented("GridItem.Size with a negative or non-finite minimum") }
            if !(maximum >= 0) { nashiUnimplemented("GridItem.Size with a negative or NaN maximum") }
            if case .flexible = item.size, maximum < minimum {
                nashiUnimplemented("GridItem.Size.flexible with a maximum below its minimum")
            }
        }
    }
}

/// The columns for a proposed length, which is NaN where none is proposed. Fixed items and the spacings
/// come off first; the other items share what is left in their order, each taking the equal share of what
/// remains, within its bounds. An adaptive item fills its share with as many columns as keep its minimum.
private func tracks(_ items: [GridItem], in proposed: CGFloat) -> [Track] {
    func spacing(_ item: GridItem) -> CGFloat { item.spacing ?? defaultTrackSpacing }
    var remaining = proposed - items.dropLast().reduce(0) { $0 + spacing($1) }
    var sharing = 0
    for item in items {
        if case let .fixed(length) = item.size { remaining -= length } else { sharing += 1 }
    }
    var result: [Track] = []
    for item in items {
        var share: CGFloat {
            if proposed.isNaN { return 10 }
            if !proposed.isFinite || proposed == .greatestFiniteMagnitude { return .infinity }
            return max(0, remaining / CGFloat(sharing))
        }
        var length: CGFloat
        var count = 1
        switch item.size {
        case let .fixed(fixed):
            result.append(Track(length: fixed, spacing: spacing(item), alignment: item.alignment))
            continue
        case let .flexible(minimum, maximum):
            length = min(max(share, minimum), maximum)
        case let .adaptive(minimum, maximum):
            let offered = share
            if offered.isFinite {
                let step = minimum + spacing(item)
                let fit = ((offered + spacing(item)) / step).rounded(.down)
                if !(step > 0 && fit <= trackLimit) { nashiUnimplemented("GridItem.Size.adaptive with more than 10000 columns") }
                count = max(1, Int(fit))
            }
            length = max(0, min(maximum, (offered - CGFloat(count - 1) * spacing(item)) / CGFloat(count)))
        }
        for _ in 0..<count { result.append(Track(length: length, spacing: spacing(item), alignment: item.alignment)) }
        remaining -= CGFloat(count) * length + CGFloat(count - 1) * spacing(item)
        sharing -= 1
    }
    return result
}

private func extent(_ tracks: [Track]) -> CGFloat {
    tracks.reduce(0) { $0 + $1.length } + tracks.dropLast().reduce(0) { $0 + $1.spacing }
}

// MARK: - Lines

/// A row of a vertical grid, or a column of a horizontal one: some cells, or one header or footer.
private struct Line {
    var cells: [Int]
    let role: LazyRole
    let section: Int?
}

private func lines(of items: [LazyItem], across count: Int) -> [Line] {
    var result: [Line] = []
    for (index, item) in items.enumerated() {
        if item.role == .row, let last = result.last, last.role == .row, last.section == item.section, last.cells.count < count {
            result[result.count - 1].cells.append(index)
        } else {
            result.append(Line(cells: [index], role: item.role, section: item.section))
        }
    }
    return result
}

private struct GridKey: Equatable {
    var cross: CGFloat
    var items: [GridItem]
}

@MainActor private final class GridState {
    /// How many sections of a `ForEach` of sections to evaluate, and how many the last walk left out.
    var reach = 1
    var unbuilt = 0
    /// Where the scroll view's frame ended when the grid was last drawn.
    var frameEnd: CGFloat?
    /// The last scroll that left lines unbuilt: where what shows starts, and the first line it mounts.
    var skip: (low: CGFloat, first: Int)?
    var key: GridKey?
    /// The lines that have been seen or passed, by their first cell.
    var lengths: [ObjectIdentifier: CGFloat] = [:]
    var gaps: [ObjectIdentifier: CGFloat] = [:]
    var roles: [ObjectIdentifier: LazyRole] = [:]
    /// The length taken for a line that has not been built: the mean of its kind among those the first
    /// layout showed.
    var units: [LazyRole: CGFloat] = [:]
    /// The lines the first layout showed, and the last section among them.
    var first: (lines: Set<ObjectIdentifier>, section: Int)?
    var visible: Set<ObjectIdentifier> = []
    var lastVisible: Int?
    var reported: CGFloat = 0
    /// The first cell on screen and where its line started, which a change of the cross length keeps in place.
    var anchor: (cell: ObjectIdentifier, start: CGFloat, offset: CGFloat)?
    /// Set once a section after those the first layout showed has been built.
    var revised = false

    func mean(_ role: LazyRole?) -> CGFloat? {
        let known = lengths.filter { role == nil || roles[$0.key] == role }.values
        return known.isEmpty ? nil : known.reduce(0, +) / CGFloat(known.count)
    }
    func estimate(_ role: LazyRole) -> CGFloat? { units[role] ?? mean(role) ?? units[.row] ?? mean(.row) ?? mean(nil) }
    func forget() {
        lengths = [:]
        gaps = [:]
        units = [:]
        first = nil
        revised = false
    }
}

/// One grid's layout: `horizontal` is true for a LazyHGrid.
@MainActor private struct GridLayout {
    let engine: ViewEngine
    let environment: EnvironmentValues
    let horizontal: Bool
    let items: [GridItem]
    let alignment: Alignment
    let spacing: CGFloat?
    let pinned: PinnedScrollableViews
    let cells: [LazyItem]
    /// The sections not evaluated, which follow the first `end` cells.
    let deferral: GridDeferral
    let state: GridState

    func along(_ size: CGSize) -> CGFloat { horizontal ? size.width : size.height }
    func across(_ size: CGSize) -> CGFloat { horizontal ? size.height : size.width }
    func size(_ along: CGFloat, _ across: CGFloat) -> CGSize {
        horizontal ? CGSize(width: along, height: across) : CGSize(width: across, height: along)
    }
    func key(_ line: Line) -> ObjectIdentifier { ObjectIdentifier(cells[line.cells[0]].node) }

    func build(_ index: Int, appearing: Bool) -> ViewLayout {
        let item = cells[index]
        let view = (item.view as? DeferredCell)?.make() ?? item.view
        func make() -> ViewLayout {
            EvaluationContext.overlaysContent.withValue(false) {
                stackAxis.$value.withValue(horizontal) {
                    dividerAxis.$value.withValue(horizontal) {
                        engine.build(view, node: item.node, environment: environment, revision: item.revision)
                    }
                }
            }
        }
        return appearing ? make() : engine.measuringRows(make)
    }

    /// The cells of a line as they are built, and the line's length: that of its longest cell. A header or
    /// footer is offered the grid's whole breadth.
    func measure(_ line: Line, _ tracks: [Track], breadth: CGFloat, appearing: Bool) -> (layouts: [ViewLayout], length: CGFloat) {
        let layouts = line.cells.map { build($0, appearing: appearing) }
        let lengths = layouts.enumerated().map { column, layout -> CGFloat in
            let offered = line.role == .row ? tracks[column].length : breadth
            return layout.count == 0 ? 0 : along(layout.size(size(.nan, offered)))
        }
        return (layouts, lengths.max() ?? 0)
    }

    /// The default space between two lines: the largest a stack would put between the cells of a column.
    func defaultGap(_ first: [ViewLayout], _ second: [ViewLayout]) -> CGFloat {
        let count = first.count == 1 || second.count == 1 ? max(first.count, second.count) : min(first.count, second.count)
        return (0..<count).map {
            defaultStackGap(first[min($0, first.count - 1)], second[min($0, second.count - 1)], axis: horizontal)
        }.max() ?? defaultTrackSpacing
    }

    /// The first line of each kind with its length at this breadth, which stands for its kind until the lines
    /// are measured.
    func samples(_ lines: [Line], _ tracks: [Track], breadth: CGFloat) -> [(line: Line, length: CGFloat)] {
        var seen: Set<LazyRole> = []
        return lines.filter { seen.insert($0.role).inserted }.map {
            ($0, measure($0, tracks, breadth: breadth, appearing: false).length)
        }
    }

    func gap(before line: Line) -> CGFloat {
        if let spacing { return max(0, spacing) }
        return state.gaps[key(line)] ?? defaultTrackSpacing
    }

    /// The places of all the lines from what is known of them; `unit` stands for a line nothing is known about.
    func positions(_ lines: [Line], unit: CGFloat) -> (starts: [CGFloat], total: CGFloat) {
        var position: CGFloat = 0
        var starts: [CGFloat] = []
        for (index, line) in lines.enumerated() {
            if index > 0 { position += gap(before: line) }
            starts.append(position)
            position += state.lengths[key(line)] ?? state.estimate(line.role) ?? unit
        }
        return (starts, position)
    }

    /// The content's length. Until a later section is built, a header or footer that the first layout did
    /// not show is counted as a row, though it is placed by its own length.
    func contentLength(_ lines: [Line], unit: CGFloat) -> CGFloat {
        var total = positions(lines, unit: unit).total + unbuiltLength(lines, unit: unit)
        guard !state.revised, let first = state.first, let row = state.units[.row] else { return total }
        for line in lines where line.role != .row && !first.lines.contains(key(line)) {
            total += row - (state.lengths[key(line)] ?? state.estimate(line.role) ?? unit)
        }
        return total
    }

    /// The length taken for the sections not evaluated: each as long as the mean of those that are, where a
    /// header or footer counts as a row until a later section is built.
    func unbuiltLength(_ lines: [Line], unit: CGFloat) -> CGFloat {
        guard deferral.unbuilt > 0, deferral.reached > 0 else { return 0 }
        var sum: CGFloat = 0
        for line in lines where line.section != nil && line.cells[0] < deferral.end {
            let role = state.revised ? line.role : .row
            sum += gap(before: line)
            sum += line.role == role ? state.lengths[key(line)] ?? state.estimate(role) ?? unit : state.estimate(role) ?? unit
        }
        return sum / CGFloat(deferral.reached) * CGFloat(deferral.unbuilt)
    }

    /// The length of the first row, or of the first line where there is none, built unseen where the grid
    /// knows no length yet.
    func firstLength(_ lines: [Line], _ tracks: [Track], breadth: CGFloat) -> CGFloat {
        guard state.mean(nil) == nil, let line = lines.first(where: { $0.role == .row }) ?? lines.first else { return 0 }
        return measure(line, tracks, breadth: breadth, appearing: false).length
    }

    /// The breadth of the grid for a proposal: the proposed length, or that of the columns where they are longer.
    func breadth(_ offered: CGFloat) -> CGFloat {
        if items.isEmpty { return 0 }
        let own = extent(tracks(items, in: offered))
        return offered.isNaN ? own : max(offered == .greatestFiniteMagnitude ? .infinity : offered, own)
    }

    func sizing(_ offer: CGSize) -> CGSize {
        let breadth = breadth(across(offer))
        if items.isEmpty { return .zero }
        let columns = tracks(items, in: breadth)
        let lines = lines(of: cells, across: columns.count)
        // Lengths measured across another breadth do not hold.
        if let key = state.key, key != GridKey(cross: breadth, items: items) {
            let units = Dictionary(uniqueKeysWithValues: samples(lines, columns, breadth: breadth).map {
                ($0.line.role, $0.length)
            })
            var total: CGFloat = 0
            for (index, line) in lines.enumerated() { total += (index > 0 ? gap(before: line) : 0) + units[line.role]! }
            state.reported = total + total / CGFloat(max(1, deferral.reached)) * CGFloat(deferral.unbuilt)
        } else {
            state.reported = contentLength(lines, unit: firstLength(lines, columns, breadth: breadth))
        }
        return size(state.reported, breadth)
    }

    func draw(_ rect: CGRect) -> Preferences {
        guard let window = engine.host?.window else { return [:] }
        let scope = engine.scrollScope
        let rendering = !HiddenLayout.active && !engine.isMeasuringListRow
        if items.isEmpty {
            if rendering { leave(allBut: []) }
            return [:]
        }
        let visible = scope?.visible ?? window.bounds
        let origin = horizontal ? rect.minX : rect.minY
        let low = (horizontal ? visible.minX : visible.minY) - origin
        let high = (horizontal ? visible.maxX : visible.maxY) - origin
        let shown = visible.width > 0 && visible.height > 0
        let breadth = across(rect.size)
        let columns = tracks(items, in: breadth)
        let lines = lines(of: cells, across: columns.count)
        let gridKey = GridKey(cross: breadth, items: items)
        var rearranged = false
        if state.key != gridKey {
            rearranged = state.key.map { $0.items == items } == true
            state.key = gridKey
            state.forget()
            // The kept row's new place counts a header before it by its own length, not as a row.
            if rearranged {
                for sample in samples(lines, columns, breadth: breadth) {
                    state.lengths[key(sample.line)] = sample.length
                    state.roles[key(sample.line)] = sample.line.role
                }
            }
        }
        let unit = firstLength(lines, columns, breadth: breadth)
        func intersects(_ start: CGFloat, _ length: CGFloat) -> Bool {
            shown && start < high && start + length > low
        }

        let estimated = positions(lines, unit: unit)
        // A new breadth keeps the first cell on screen where it was.
        if rearranged && rendering, let anchor = state.anchor,
           let line = lines.firstIndex(where: { $0.cells.contains { ObjectIdentifier(cells[$0].node) == anchor.cell } }) {
            keep(estimated.starts[line] - anchor.start, from: anchor.offset, total: contentLength(lines, unit: unit))
        }
        // The sections on screen, whose pinned views are on screen with them.
        var ranges: [Int: (start: CGFloat, end: CGFloat)] = [:]
        for (index, line) in lines.enumerated() {
            guard let section = line.section else { continue }
            let start = estimated.starts[index]
            let end = start + (state.lengths[key(line)] ?? state.estimate(line.role) ?? unit)
            ranges[section] = (min(ranges[section]?.start ?? start, start), max(ranges[section]?.end ?? end, end))
        }
        func isPinned(_ line: Line) -> Bool {
            line.role == .header && pinned.contains(.sectionHeaders) || line.role == .footer && pinned.contains(.sectionFooters)
        }
        // Where each section goes on after its header, which a pinned footer does not pass.
        var bodies: [Int: CGFloat] = [:]
        for (index, line) in lines.enumerated() where line.role == .header && index + 1 < lines.count {
            bodies[line.section!] = estimated.starts[index + 1]
        }

        // A scroll that leaves two of the view's lengths or more between where its frame ended and what now shows
        // leaves the lines between unbuilt. A LazyHGrid then mounts from the column boundary nearest the new
        // leading edge, a LazyVGrid from the row the edge is in (cells_built_by_one_jump_*).
        let jumping = scope?.jumping == true
        if rendering && !jumping, let frame = scope?.pinning {
            let length = along(frame.size)
            if let end = state.frameEnd, length > 0, low - end >= 2 * length {
                let first = lines.indices.first { index in
                    let own = state.lengths[key(lines[index])] ?? state.estimate(lines[index].role) ?? unit
                    let span = horizontal && index + 1 < lines.count ? (own + gap(before: lines[index + 1])) / 2 : own
                    return estimated.starts[index] + span > low
                }
                state.skip = first.map { (low, $0) }
            } else if state.skip?.low != low {
                state.skip = nil
            }
            state.frameEnd = (horizontal ? frame.maxX : frame.maxY) - origin
        }
        let skip = state.skip

        var layouts: [Int: [ViewLayout]] = [:]
        var starts: [CGFloat] = []
        var lengths: [CGFloat] = []
        var appearing: [Int] = []
        var shownLengths: [(LazyRole, CGFloat)] = []
        var updates: [[() -> Void]] = []
        var position: CGFloat = 0
        /// Where the line before ends: the line after it is built while this is on this side of the far edge.
        var previousEnd: CGFloat?
        var previousBuilt: [ViewLayout]?
        let previous = state.lastVisible
        for (index, line) in lines.enumerated() {
            let lineKey = key(line)
            let known = state.lengths[lineKey] ?? state.estimate(line.role) ?? unit
            if index > 0 { position += gap(before: line) }
            let section = line.section.flatMap { ranges[$0] }
            let sectionShows = section.map { intersects($0.start, $0.end - $0.start) } ?? false
            var appears = intersects(position, max(known, 0.001)) || isPinned(line) && line.role == .header && sectionShows
            // A pinned footer is on screen where it is put, at the far end of what shows.
            if isPinned(line), line.role == .footer, sectionShows, let range = section,
               let end = scope?.pinning.map({ (horizontal ? $0.maxX : $0.maxY) - origin }) {
                appears = intersects(min(position, max(end - known, bodies[line.section!] ?? range.start)), known)
            }
            if let skip, index < skip.first, !isPinned(line) { appears = false }
            // Scrolling on builds every line it passes, so that their places are known.
            let passed = shown && !jumping && skip == nil && previous.map { index > $0 } == true && position + known <= low
            // The line after one that ends in what shows is built too, except by a LazyHGrid after a skip, and the
            // line before the first after a skip.
            let follows = !(horizontal && skip != nil) && previousEnd.map { $0 > low && $0 < high } == true
            let ahead = !appears && !passed && shown && (follows || index + 1 == skip?.first)
            var length = known
            var built: [ViewLayout]?
            if appears || passed || ahead {
                let start = engine.updatePosition
                let measured = measure(line, columns, breadth: breadth, appearing: appears && rendering)
                updates.append(engine.takeUpdates(from: start))
                built = measured.layouts
                if appears || passed {
                    length = measured.length
                    state.lengths[lineKey] = length
                    state.roles[lineKey] = line.role
                }
                if appears {
                    layouts[index] = measured.layouts
                    appearing.append(index)
                    shownLengths.append((line.role, length))
                }
                if spacing == nil, index > 0, let before = previousBuilt {
                    let space = defaultGap(before, measured.layouts)
                    position += space - gap(before: line)
                    state.gaps[lineKey] = space
                }
            }
            previousBuilt = built
            previousEnd = appears ? position + length : nil
            starts.append(position)
            lengths.append(length)
            position += length
        }
        for actions in updates.reversed() { engine.appendUpdates(actions) }

        // Another section is evaluated while what shows reaches past the last one.
        let last = lines.indices.last { lines[$0].cells[0] < deferral.end }
        let reachesOn = deferral.unbuilt > 0 && shown && last.map { starts[$0] + lengths[$0] < high } != false
        if rendering {
            if reachesOn {
                state.reach = max(state.reach, deferral.reached + 1)
                engine.invalidate()
            }
            for role in [LazyRole.row, .header, .footer] where state.units[role] == nil {
                let seen = shownLengths.filter { $0.0 == role }.map(\.1)
                if !seen.isEmpty { state.units[role] = seen.reduce(0, +) / CGFloat(seen.count) }
            }
            if let first = state.first {
                if lines.contains(where: { $0.section.map { $0 > first.section } == true && state.lengths[key($0)] != nil }) {
                    state.revised = true
                }
            } else if !appearing.isEmpty && !reachesOn {
                state.first = (Set(appearing.map { key(lines[$0]) }), appearing.compactMap { lines[$0].section }.max() ?? 0)
            }
            leave(allBut: Set(appearing.flatMap { lines[$0].cells }.map { ObjectIdentifier(cells[$0].node) }))
            // Outside a scroll view nothing else lays the grid out again with what drawing measured.
            if scope == nil && contentLength(lines, unit: unit) != state.reported { engine.invalidate() }
            if let last = appearing.last(where: { !isPinned(lines[$0]) }) { state.lastVisible = last }
            let offset = scope?.state.map { horizontal ? $0.container.contentOffset.x : $0.container.contentOffset.y } ?? 0
            state.anchor = appearing.first(where: { lines[$0].role == .row }).map {
                (ObjectIdentifier(cells[lines[$0].cells[0]].node), starts[$0], offset)
            }
        }
        // A line that leaves the data is gone with its measure.
        let present = Set(lines.map(key))
        state.lengths = state.lengths.filter { present.contains($0.key) }

        // Pinned views stay within what no inset covers, pushed by their own section's other end.
        let pinning = scope?.pinning
        let pinLow = pinning.map { (horizontal ? $0.minX : $0.minY) - origin }
        let pinHigh = pinning.map { (horizontal ? $0.maxX : $0.maxY) - origin }
        var placed = starts
        for (index, line) in lines.enumerated() where isPinned(line) {
            guard let section = line.section, let pinLow, let pinHigh else { continue }
            let members = lines.indices.filter { lines[$0].section == section }
            let first = members.first!, last = members.last!
            if line.role == .header {
                let body = lines[last].role == .footer ? last - 1 : last
                let end = starts[body] + lengths[body]
                var start = max(starts[index], min(pinLow, end - lengths[index]))
                // A header with no place on screen is put ahead of its section.
                if start != starts[index] && !intersects(start, lengths[index]) { start = starts[first] - lengths[index] }
                placed[index] = start
            } else {
                let body = lines[first].role == .header ? first + 1 : first
                placed[index] = min(starts[index], max(pinHigh - lengths[index], starts[body]))
            }
        }

        // The columns stand in the grid by its alignment, or from its leading edge where they are longer.
        let rightToLeft = environment.layoutDirection == .rightToLeft
        let fraction = horizontal ? alignment.vertical.fraction : alignment.horizontal.fraction
        var offsets: [CGFloat] = []
        var offset = max(0, breadth - extent(columns)) * fraction
        for track in columns {
            offsets.append(offset)
            offset += track.length + track.spacing
        }
        func mirrored(_ frame: CGRect) -> CGRect {
            guard rightToLeft && !horizontal else { return frame }
            return CGRect(x: rect.minX + rect.maxX - frame.maxX, y: frame.minY, width: frame.width, height: frame.height)
        }
        func area(_ index: Int, column: Int) -> CGRect {
            let whole = lines[index].role != .row
            let start = origin + placed[index], cross = whole ? 0 : offsets[column]
            let width = whole ? breadth : columns[column].length
            return horizontal ? CGRect(x: start, y: rect.minY + cross, width: lengths[index], height: width)
                : CGRect(x: rect.minX + cross, y: start, width: width, height: lengths[index])
        }
        /// A built cell's frame in its area, and the proposal it answers there.
        func cell(_ layout: ViewLayout, _ index: Int, column: Int) -> (CGRect, CGSize) {
            let target = mirrored(area(index, column: column))
            let whole = lines[index].role != .row
            let proposal = whole ? size(.nan, breadth) : target.size
            let own = whole ? alignment : columns[column].alignment ?? alignment
            return (SwiftUI.placed(layout.size(proposal), in: target, alignment: own, environment: environment), proposal)
        }

        for (index, line) in lines.enumerated() {
            for (column, item) in line.cells.enumerated() {
                let target = mirrored(area(index, column: column))
                for id in cells[item].ids {
                    scope?.targets.append((ScrollTag(node: ObjectIdentifier(cells[item].node), id: id), target))
                }
            }
        }
        var preferences: Preferences = [:]
        // Pinned views are drawn over the cells.
        let order = appearing.filter { !isPinned(lines[$0]) } + appearing.filter { isPinned(lines[$0]) }
        let firstRegion = engine.tapRegions.count
        for index in order {
            guard let built = layouts[index] else { continue }
            let before = engine.tapRegions.count
            for (column, layout) in built.enumerated() where layout.count > 0 {
                let (frame, proposal) = cell(layout, index, column: column)
                merge(&preferences, layout.render(in: frame, proposal: proposal))
            }
            // What is drawn over the cells takes the tap first.
            if isPinned(lines[index]) {
                let regions = Array(engine.tapRegions[before...])
                engine.tapRegions.removeSubrange(before...)
                engine.tapRegions.insert(contentsOf: regions, at: firstRegion)
            }
        }
        return preferences
    }

    /// The cells that were on screen and are not among `now` leave it.
    private func leave(allBut now: Set<ObjectIdentifier>) {
        for item in cells where state.visible.contains(ObjectIdentifier(item.node)) && !now.contains(ObjectIdentifier(item.node)) {
            item.node.leaveListViewport()
        }
        state.visible = now
    }

    /// Moves the scroll view around the grid by `delta` along its axis, within the grid's new length. An offset
    /// that was past the new end is only brought back to it.
    private func keep(_ delta: CGFloat, from previous: CGFloat, total: CGFloat) {
        guard delta != 0, delta.isFinite, let scroll = engine.scrollScope?.state?.container,
              scroll.axes.contains(horizontal ? .horizontal : .vertical) else { return }
        var offset = scroll.contentOffset
        let lead = horizontal ? scroll.insets.left : scroll.insets.top
        let trail = horizontal ? scroll.insets.right : scroll.insets.bottom
        let furthest = max(-lead, total - along(scroll.bounds.size) + trail)
        guard previous <= furthest else { return }
        let moved = min(max((horizontal ? offset.x : offset.y) + delta, -lead), furthest)
        if horizontal { offset.x = moved } else { offset.y = moved }
        guard offset != scroll.contentOffset else { return }
        scroll.contentOffset = offset
        engine.invalidate()
    }
}

@MainActor private func lazyGridLayout<Content: View>(_ content: Content, items: [GridItem], horizontal: Bool,
                                                      alignment: Alignment, spacing: CGFloat?, pinned: PinnedScrollableViews,
                                                      engine: ViewEngine, node: ViewNode, environment: EnvironmentValues,
                                                      revision: Int) -> ViewLayout {
    requireLengths(items)
    if let spacing, !spacing.isFinite {
        nashiUnimplemented(horizontal ? "LazyHGrid.spacing that is not finite" : "LazyVGrid.spacing that is not finite")
    }
    let state = node.updateValue as? GridState ?? GridState()
    node.updateValue = state
    let deferral = GridDeferral(reach: state.reach)
    var list = LazyList(deferral: deferral)
    list.collect(content, node: node.child(0), engine: engine, environment: environment, revision: revision,
                 ids: [], role: .row, section: nil)
    state.unbuilt = deferral.unbuilt
    let layout = GridLayout(engine: engine, environment: environment, horizontal: horizontal, items: items,
                            alignment: alignment, spacing: spacing, pinned: pinned, cells: list.items,
                            deferral: deferral, state: state)
    return ViewLayout(count: 1, sizing: { layout.sizing($0) }, draw: { rect, _ in layout.draw(rect) })
}
