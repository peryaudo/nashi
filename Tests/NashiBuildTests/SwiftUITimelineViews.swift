// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

/// What the target itself promises of a `TimelineView`: it stops while its list row is scrolled
/// out or its tab is not shown, and a pause keeps the date that is shown.
///
/// The first argument is the longest wait for an update, in seconds. A second one breaks the run on
/// purpose, to show that it fails: `hidden-goes-on` leaves the rows in sight where they are to be
/// scrolled out, and `return-stays-still` does not scroll them back.
///
/// That a view does not advance is read only after a `TimelineView` in sight beside it, with the same
/// schedule, has made as many updates as the check of advancing asks for.
@main @MainActor struct TimelineViews {
    private final class Journal {
        var dates: [String: [Date]] = [:]
        var pulls: [String: Int] = [:]
        var pause: ((Bool) -> Void)?
        var select: ((Int) -> Void)?
        var write: (() -> Void)?
        func count(_ key: String) -> Int { dates[key, default: []].count }
        func note(_ key: String, _ date: Date) -> Color {
            dates[key, default: []].append(date)
            return Color(UIColor.blue)
        }
    }

    /// Entries 20 ms apart that count what is read of them: a clock reads on while it runs, also
    /// when nothing evaluates its content.
    private struct Counted: TimelineSchedule {
        let journal: Journal
        let key: String
        func entries(from start: Date, mode: TimelineScheduleMode) -> AnySequence<Date> {
            AnySequence { () -> AnyIterator<Date> in
                var date = start
                return AnyIterator {
                    journal.pulls[key, default: 0] += 1
                    defer { date = date.addingTimeInterval(0.02) }
                    return date
                }
            }
        }
    }

    private struct Ticking: View {
        let journal: Journal
        let key: String
        var body: some View {
            TimelineView(Counted(journal: journal, key: key)) { context in
                journal.note(key, context.date)
            }
            .frame(height: 40)
        }
    }

    private struct Around<Content: View>: View {
        @ViewBuilder let content: Content
        var body: some View { content }
    }

    private struct Pausing: View {
        let journal: Journal
        @State private var paused = false
        var body: some View {
            journal.pause = { paused = $0 }
            return TimelineView(.animation(minimumInterval: 0.02, paused: paused)) { context in
                journal.note("pause", context.date)
            }
        }
    }

    private struct Tabs: View {
        let journal: Journal
        @State private var selection = 0
        @State private var writes = 0
        var body: some View {
            journal.select = { selection = $0 }
            journal.write = { writes += 1 }
            return TabView(selection: $selection) {
                NavigationStack {
                    VStack {
                        Color(UIColor.green).frame(height: CGFloat(10 + writes))
                        Ticking(journal: journal, key: "tab")
                        TimelineView(Counted(journal: journal, key: "empty")) { context in
                            if context.date < .distantPast { Color(UIColor.blue) }
                        }
                    }
                }
                .tag(0)
                Color(UIColor.green).tag(1)
            }
        }
    }

    private static let limit = TimeInterval(CommandLine.arguments[1])!
    private static let broken = CommandLine.arguments.count > 2 ? CommandLine.arguments[2] : nil

    static func main() {
        precondition([nil, "hidden-goes-on", "return-stays-still"].contains(broken), "unknown mode")
        rows()
        tabs()
        pause()
    }

    private static func rows() {
        let journal = Journal()
        let keys = ["bare", "stacked", "custom", "button", "around"]
        let window = mount(VStack(spacing: 0) {
            Ticking(journal: journal, key: "beside")
            List {
                TimelineView(Counted(journal: journal, key: "bare")) { context in
                    journal.note("bare", context.date)
                }
                HStack {
                    TimelineView(Counted(journal: journal, key: "stacked")) { context in
                        journal.note("stacked", context.date)
                    }
                }
                Ticking(journal: journal, key: "custom")
                Button {} label: { Ticking(journal: journal, key: "button") }
                Around { Button {} label: { Ticking(journal: journal, key: "around") } }
                ForEach(0..<60, id: \.self) { _ in Color(UIColor.green).frame(height: 40) }
            }
        })
        defer { window.isHidden = true; window.rootViewController = nil }
        let scroll = all(window.rootViewController!.view).compactMap { $0 as? UIScrollView }.first!
        let rest = scroll.contentOffset

        waitForUpdates(keys, journal.count, "Every row in sight advances")
        if broken != "hidden-goes-on" {
            scroll.setContentOffset(CGPoint(x: 0, y: rest.y + 1500), animated: false)
        }
        window.layoutIfNeeded()
        expectStill(keys, journal, "A row out of sight reads no more entries")
        if broken != "return-stays-still" { scroll.setContentOffset(rest, animated: false) }
        waitForUpdates(keys, journal.count, "A row back in sight advances again",
                       limit: broken == "return-stays-still" ? 2 : limit)
    }

    private static func tabs() {
        let journal = Journal()
        let keys = ["tab", "empty"]
        let window = mount(VStack(spacing: 0) {
            Ticking(journal: journal, key: "beside")
            Tabs(journal: journal)
        })
        defer { window.isHidden = true; window.rootViewController = nil }
        func pulls(_ key: String) -> Int { journal.pulls[key, default: 0] }
        waitForUpdates(keys, pulls, "A shown tab advances")
        journal.select!(1)
        window.layoutIfNeeded()
        expectStill(keys, journal, "A tab not shown reads no more entries")
        journal.write!()
        window.layoutIfNeeded()
        expectStill(keys, journal, "Nor after its parent is evaluated again")
        journal.select!(0)
        waitForUpdates(keys, pulls, "A tab shown again advances again")
    }

    private static func pause() {
        let journal = Journal()
        let window = mount(VStack(spacing: 0) {
            TimelineView(.animation(minimumInterval: 0.02)) { context in
                journal.note("beside", context.date)
            }
            Pausing(journal: journal)
        })
        defer { window.isHidden = true; window.rootViewController = nil }
        waitForUpdates(["pause"], journal.count, "The running timeline advances")
        let shown = journal.dates["pause"]!.last!
        let runs = journal.count("pause")
        // Rendered at once, so no update comes between the reading and the pause.
        journal.pause!(true)
        window.layoutIfNeeded()
        waitForUpdates(["beside"], journal.count, "The view beside the paused one advances")
        let paused = journal.dates["pause"]!.dropFirst(runs)
        precondition(!paused.isEmpty && paused.allSatisfy { $0 == shown }, "A pause keeps the shown date")
        journal.pause!(false)
        wait("A resumed timeline advances", limit: limit) {
            journal.dates["pause"]!.last! > shown ? [] : ["pause"]
        }
    }

    /// Waits for more than two further updates of each of `keys`.
    private static func waitForUpdates(_ keys: [String], _ count: (String) -> Int, _ message: String,
                                       limit: TimeInterval = limit) {
        let before = keys.map(count)
        wait(message, limit: limit) { keys.indices.filter { count(keys[$0]) <= before[$0] + 2 }.map { keys[$0] } }
    }

    /// That `keys` read no entries while the view beside them updates, once it has been seen to
    /// update since the change that hid them.
    private static func expectStill(_ keys: [String], _ journal: Journal, _ message: String) {
        waitForUpdates(["beside"], journal.count, message)
        let before = keys.map { journal.pulls[$0, default: 0] }
        waitForUpdates(["beside"], journal.count, message)
        let onward = keys.indices.filter { journal.pulls[keys[$0], default: 0] != before[$0] }.map { keys[$0] }
        if !onward.isEmpty { fatalError("\(message): went on: \(onward.joined(separator: ", "))") }
    }

    /// Runs the run loop until `lagging` names no view.
    private static func wait(_ message: String, limit: TimeInterval, lagging: () -> [String]) {
        let end = Date(timeIntervalSinceNow: limit)
        while true {
            let names = lagging()
            if names.isEmpty { return }
            if Date() > end { fatalError("\(message): did not advance: \(names.joined(separator: ", "))") }
            _ = RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
        }
    }

    private static func mount(_ view: some View) -> UIWindow {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        return window
    }

    private static func all(_ view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap { all($0) }
    }
}
