// SPDX-License-Identifier: Apache-2.0

// Declaration inventory: docs/spec/SwiftUI/TimelineView.md.

import Foundation
import Observation
internal import NashiRuntime

public protocol TimelineSchedule {
    typealias Mode = TimelineScheduleMode
    associatedtype Entries : Sequence where Entries.Element == Date
    func entries(from startDate: Date, mode: Self.Mode) -> Self.Entries
}

public enum TimelineScheduleMode: Sendable {
    case normal
    case lowFrequency
}

// The simulator's animation entries stand 1/120 s apart.
private let timelineFrame = 1.0 / 120

public struct AnimationTimelineSchedule: TimelineSchedule, Sendable {
    public struct Entries: Sequence {
        fileprivate let start: Date
        fileprivate let interval: Double
        fileprivate let isEmpty: Bool
        // Each date is the one before plus the interval, rounding and all.
        public func makeIterator() -> AnyIterator<Date> {
            var date = start
            return AnyIterator {
                guard !isEmpty else { return nil }
                defer { date = date.addingTimeInterval(interval) }
                return date
            }
        }
    }
    private let minimumInterval: Double?
    private let paused: Bool
    public init(minimumInterval: Double? = nil, paused: Bool = false) {
        self.minimumInterval = minimumInterval
        self.paused = paused
    }
    public func entries(from start: Date, mode: TimelineScheduleMode) -> Entries {
        Entries(start: start, interval: minimumInterval ?? timelineFrame, isEmpty: paused || mode == .lowFrequency)
    }
    // A view is updated no faster than the frames, whatever the interval says.
    fileprivate var drawn: Self {
        Self(minimumInterval: minimumInterval.map { $0 > timelineFrame ? $0 : timelineFrame }, paused: paused)
    }
}

public struct EveryMinuteTimelineSchedule: TimelineSchedule, Sendable {
    public struct Entries: Sequence, IteratorProtocol, Sendable {
        fileprivate var minute: Double
        public mutating func next() -> Date? {
            defer { minute += 1 }
            return Date(timeIntervalSinceReferenceDate: minute * 60)
        }
    }
    public init() {}
    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> Entries {
        // The reference date is on a whole minute.
        Entries(minute: (startDate.timeIntervalSinceReferenceDate / 60).rounded(.down))
    }
}

public struct ExplicitTimelineSchedule<Entries>: TimelineSchedule where Entries : Sequence, Entries.Element == Date {
    private let dates: Entries
    public init(_ dates: Entries) { self.dates = dates }
    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> Entries { dates }
}

public struct PeriodicTimelineSchedule: TimelineSchedule, Sendable {
    public struct Entries: Sequence, IteratorProtocol, Sendable {
        fileprivate var date: Date
        fileprivate let interval: TimeInterval
        public mutating func next() -> Date? {
            defer { date = date.addingTimeInterval(interval) }
            return date
        }
    }
    private let start: Date
    fileprivate let interval: TimeInterval
    public init(from startDate: Date, by interval: TimeInterval) {
        start = startDate
        self.interval = interval
    }
    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> Entries {
        // Toward zero: a date before the start gets the boundary after it.
        let count = (startDate.timeIntervalSince(start) / interval).rounded(.towardZero)
        return Entries(date: start.addingTimeInterval(count * interval), interval: interval)
    }
}

extension TimelineSchedule where Self == AnimationTimelineSchedule {
    public static var animation: AnimationTimelineSchedule { AnimationTimelineSchedule() }
    public static func animation(minimumInterval: Double? = nil, paused: Bool = false) -> AnimationTimelineSchedule { AnimationTimelineSchedule(minimumInterval: minimumInterval, paused: paused) }
}

extension TimelineSchedule where Self == EveryMinuteTimelineSchedule {
    public static var everyMinute: EveryMinuteTimelineSchedule { EveryMinuteTimelineSchedule() }
}

extension TimelineSchedule where Self == PeriodicTimelineSchedule {
    public static func periodic(from startDate: Date, by interval: TimeInterval) -> PeriodicTimelineSchedule { PeriodicTimelineSchedule(from: startDate, by: interval) }
}

extension TimelineSchedule {
    public static func explicit<S>(_ dates: S) -> ExplicitTimelineSchedule<S> where Self == ExplicitTimelineSchedule<S>, S : Sequence, S.Element == Date { ExplicitTimelineSchedule(dates) }
}

public struct TimelineView<Schedule, Content> where Schedule : TimelineSchedule {
    public struct Context {
        public enum Cadence: Comparable, Sendable {
            case live
            case seconds
            case minutes
        }
        public let date: Date
        public let cadence: Cadence
    }
    internal let schedule: Schedule
    internal let content: (Date) -> Content
    internal let closureOwner: WeakNode?
}

public typealias TimelineViewDefaultContext = TimelineView<EveryMinuteTimelineSchedule, Never>.Context

extension TimelineView: View where Content : View {
    public nonisolated init(_ schedule: Schedule, @ViewBuilder content: @escaping (TimelineViewDefaultContext) -> Content) {
        self.schedule = schedule
        self.content = { content(TimelineViewDefaultContext(date: $0, cadence: .minutes)) }
        closureOwner = EvaluationContext.closureOwner
    }

    @available(*, deprecated)
    @_disfavoredOverload
    public nonisolated init(_ schedule: Schedule, @ViewBuilder content: @escaping (TimelineView<Schedule, Content>.Context) -> Content) {
        self.schedule = schedule
        self.content = { content(Context(date: $0, cadence: .minutes)) }
        closureOwner = EvaluationContext.closureOwner
    }

    public var body: Never { nashiUnimplemented("TimelineView.body") }
}

extension TimelineView: LayoutView where Content : View {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var clock = node.updateValue as? TimelineClock
        var shown: Date?
        if let old = clock, node.inputRevision != revision, !equal(old.schedule, schedule, structural: true) {
            old.stop()
            shown = old.date
            clock = nil
        }
        let timeline = clock ?? TimelineClock(schedule, node: node, replacing: shown)
        node.updateValue = timeline
        if engine.isRendering {
            // A screen under a pushed one, a tab not shown and a host outside a window are off the screen.
            let onScreen = engine.navigationScreen?.isVisible ?? true && engine.host?.window != nil
            if !onScreen {
                timeline.stop()
            } else if !timeline.undrawn {
                let previous = timeline.date
                timeline.run(through: engine.animation.clockFrameDate)
                if timeline.date != previous { engine.noteInputInPass() }
            }
            node.removal = { timeline.stop() }
            // So is a row a list builds and does not draw, which the pass shows once it has drawn.
            timeline.drawn = false
            if onScreen { engine.enqueueDelivery { timeline.passEnded() } }
        }
        if node.dirty || node.body == nil || node.inputRevision != revision || timeline.changed {
            node.dirty = false
            node.inputRevision = revision
            node.bodyRevision = engine.nextRevision()
            timeline.changed = false
            let date = timeline.date
            node.body = EvaluationContext.deferredOwner.withValue(closureOwner?.value) {
                EvaluationContext.evaluate(on: node) {
                    withObservationTracking { NashiCostParts.measure(.timeline) { content(date) } } onChange: { [weak node] in
                        node?.invalidateObservedProperty()
                    }
                }
            }
            node.finishEvaluation()
        }
        let child = engine.build(node.body!, node: node.child(0), environment: environment, revision: node.bodyRevision)
        // Several views make one box, stacked as in a VStack; a modifier takes the box.
        guard let members = child.members, members.count > 1 else { return timeline.watching(child, engine: engine) }
        return timeline.watching(stackLayout(members, axis: false, spacing: nil, alignment: .center, environment: environment), engine: engine)
    }
}

// Kept as a node's update value by what a list has to stop when its row is scrolled out.
@MainActor internal protocol ListViewportObserver: AnyObject {
    func leftListViewport()
}

// The dates of one mounted timeline: the one its content shows, and the timer for the next.
@MainActor private final class TimelineClock: ListViewportObserver {
    let schedule: Any
    private(set) var date: Date
    var changed = false
    var drawn = false
    // Whether the last pass on screen left the view undrawn.
    private(set) var undrawn = false
    private weak var node: ViewNode?
    private var upcoming: Date?
    private var timer: Timer?
    private let entries: AnyIterator<Date>

    // A schedule without entries, as a paused one, leaves the date that was shown.
    init<Schedule: TimelineSchedule>(_ schedule: Schedule, node: ViewNode, replacing shown: Date?) {
        let now = Date()
        // On iOS a view of such a schedule never gets through its mount.
        if let periodic = schedule as? PeriodicTimelineSchedule, !(periodic.interval > 0) {
            preconditionFailure("TimelineView: a periodic schedule needs a positive interval")
        }
        entries = if let animation = schedule as? AnimationTimelineSchedule {
            Self.iterator(animation.drawn, from: now)
        } else {
            Self.iterator(schedule, from: now)
        }
        self.schedule = schedule
        self.node = node
        // The first entry is shown at once, even one still to come.
        date = entries.next() ?? shown ?? now
        upcoming = entries.next()
        advance(to: now)
    }

    private static func iterator<Schedule: TimelineSchedule>(_ schedule: Schedule, from date: Date) -> AnyIterator<Date> {
        var iterator = schedule.entries(from: date, mode: .normal).makeIterator()
        return AnyIterator { iterator.next() }
    }

    // Shows the latest entry that has arrived and that another one follows: the last entry of a
    // finite schedule is not shown unless it is the first.
    private func advance(to now: Date) {
        // An endless run of past entries goes on in a later turn.
        var budget = 1 << 16
        while let entry = upcoming, entry <= now, budget > 0 {
            upcoming = entries.next()
            guard upcoming != nil else { return }
            if date != entry { changed = true }
            date = entry
            budget -= 1
        }
    }

    func run(through clockFrame: Date? = nil) {
        if let timer {
            // An animation pass that already has a due date can draw both changes.
            guard schedule is AnimationTimelineSchedule, let clockFrame, timer.fireDate <= clockFrame else { return }
            stop()
            advance(to: clockFrame)
        } else {
            advance(to: Date())
        }
        arm()
    }

    // The layout with its drawing noted, and that of the members a container may draw instead.
    func watching(_ layout: ViewLayout, engine: ViewEngine) -> ViewLayout {
        var watched = layout
        // What is empty, or gives a list its rows, is never drawn itself and counts as drawn.
        if layout.count == 0 || layout.listEntries != nil || layout.deferredRow != nil {
            drawn = true
            return watched
        }
        watched.members = layout.members?.map { watching($0, engine: engine) }
        watched.draw = { [weak self, weak engine] rect, proposal in
            if engine?.isRendering == true { self?.drawn = true }
            return layout.draw(rect, proposal)
        }
        return watched
    }

    func passEnded() {
        let wasUndrawn = undrawn
        undrawn = !drawn
        if undrawn {
            stop()
        } else if wasUndrawn {
            run()
            if changed { node?.inputChanged() }
        }
    }

    // The row is built again, and the clock run again, when it comes back.
    func leftListViewport() { stop() }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    // The update comes a frame after its date, so that entries closer than that make one update.
    private func arm() {
        guard let upcoming, upcoming.timeIntervalSinceReferenceDate.isFinite else { return }
        let due = upcoming.addingTimeInterval(timelineFrame)
        let timer = Timer(fire: due, interval: 0, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.arrive(due) }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func arrive(_ due: Date) {
        timer = nil
        guard let node, node.engine?.host?.window != nil else { return }
        let now = Date()
        advance(to: max(now, due))
        arm()
        if schedule is AnimationTimelineSchedule, AnimationClock.joinDueFrame(node, at: now) { return }
        if NashiCostParts.enabled { node.engine?.timelinePassPending = true }
        node.inputChanged()
    }
}
