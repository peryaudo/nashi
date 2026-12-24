// SPDX-License-Identifier: Apache-2.0

// Declaration inventory: docs/spec/SwiftUI/TimelineView.md.

import Foundation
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

public struct AnimationTimelineSchedule: TimelineSchedule, Sendable {
    public struct Entries: Sequence {
        public func makeIterator() -> AnyIterator<Date> { nashiUnimplemented("AnimationTimelineSchedule.Entries.makeIterator()") }
    }
    public init(minimumInterval: Double? = nil, paused: Bool = false) { nashiUnimplemented("AnimationTimelineSchedule.init(minimumInterval:paused:)") }
    public func entries(from start: Date, mode: TimelineScheduleMode) -> Entries { nashiUnimplemented("AnimationTimelineSchedule.entries(from:mode:)") }
}

public struct EveryMinuteTimelineSchedule: TimelineSchedule, Sendable {
    public struct Entries: Sequence, IteratorProtocol, Sendable {
        public mutating func next() -> Date? { nashiUnimplemented("EveryMinuteTimelineSchedule.Entries.next()") }
    }
    public init() { nashiUnimplemented("EveryMinuteTimelineSchedule.init()") }
    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> Entries { nashiUnimplemented("EveryMinuteTimelineSchedule.entries(from:mode:)") }
}

public struct ExplicitTimelineSchedule<Entries>: TimelineSchedule where Entries : Sequence, Entries.Element == Date {
    public init(_ dates: Entries) { nashiUnimplemented("ExplicitTimelineSchedule.init(_:)") }
    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> Entries { nashiUnimplemented("ExplicitTimelineSchedule.entries(from:mode:)") }
}

public struct PeriodicTimelineSchedule: TimelineSchedule, Sendable {
    public struct Entries: Sequence, IteratorProtocol, Sendable {
        public mutating func next() -> Date? { nashiUnimplemented("PeriodicTimelineSchedule.Entries.next()") }
    }
    public init(from startDate: Date, by interval: TimeInterval) { nashiUnimplemented("PeriodicTimelineSchedule.init(from:by:)") }
    public func entries(from startDate: Date, mode: TimelineScheduleMode) -> Entries { nashiUnimplemented("PeriodicTimelineSchedule.entries(from:mode:)") }
}

extension TimelineSchedule where Self == AnimationTimelineSchedule {
    public static var animation: AnimationTimelineSchedule { nashiUnimplemented("TimelineSchedule.animation") }
    public static func animation(minimumInterval: Double? = nil, paused: Bool = false) -> AnimationTimelineSchedule { nashiUnimplemented("TimelineSchedule.animation(minimumInterval:paused:)") }
}

extension TimelineSchedule where Self == EveryMinuteTimelineSchedule {
    public static var everyMinute: EveryMinuteTimelineSchedule { nashiUnimplemented("TimelineSchedule.everyMinute") }
}

extension TimelineSchedule where Self == PeriodicTimelineSchedule {
    public static func periodic(from startDate: Date, by interval: TimeInterval) -> PeriodicTimelineSchedule { nashiUnimplemented("TimelineSchedule.periodic(from:by:)") }
}

extension TimelineSchedule {
    public static func explicit<S>(_ dates: S) -> ExplicitTimelineSchedule<S> where Self == ExplicitTimelineSchedule<S>, S : Sequence, S.Element == Date { nashiUnimplemented("TimelineSchedule.explicit(_:)") }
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
}

public typealias TimelineViewDefaultContext = TimelineView<EveryMinuteTimelineSchedule, Never>.Context

extension TimelineView: View where Content : View {
    public nonisolated init(_ schedule: Schedule, @ViewBuilder content: @escaping (TimelineViewDefaultContext) -> Content) { nashiUnimplemented("TimelineView.init(_:content:)") }

    @available(*, deprecated)
    @_disfavoredOverload
    public nonisolated init(_ schedule: Schedule, @ViewBuilder content: @escaping (TimelineView<Schedule, Content>.Context) -> Content) { nashiUnimplemented("TimelineView.init(_:content:)") }

    public var body: Never { nashiUnimplemented("TimelineView.body") }
}
