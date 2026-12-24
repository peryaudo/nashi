// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

/// What the target itself promises of a `TimelineView`: it stops while its list row is scrolled
/// out or its tab is not shown, and a pause keeps the date that is shown.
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

    static func main() {
        rows()
        tabs()
        pause()
    }

    private static func rows() {
        let journal = Journal()
        let keys = ["bare", "stacked", "custom", "button", "around"]
        let window = mount(List {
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
        })
        defer { window.isHidden = true; window.rootViewController = nil }
        let scroll = all(window.rootViewController!.view).compactMap { $0 as? UIScrollView }.first!
        let rest = scroll.contentOffset

        func advancing() -> [Bool] {
            let before = keys.map { journal.count($0) }
            run(0.3)
            return keys.indices.map { journal.count(keys[$0]) > before[$0] + 2 }
        }

        run(0.1)
        precondition(advancing() == [true, true, true, true, true], "Every row in sight advances")
        scroll.setContentOffset(CGPoint(x: 0, y: rest.y + 1500), animated: false)
        run(0.1)
        let gone = keys.map { journal.pulls[$0]! }
        run(0.3)
        precondition(keys.map { journal.pulls[$0]! } == gone, "A row out of sight reads no more entries")
        scroll.setContentOffset(rest, animated: false)
        run(0.1)
        precondition(advancing() == [true, true, true, true, true], "A row back in sight advances again")
    }

    private static func tabs() {
        let journal = Journal()
        let keys = ["tab", "empty"]
        let window = mount(Tabs(journal: journal))
        defer { window.isHidden = true; window.rootViewController = nil }
        func reading() -> [Bool] {
            let before = keys.map { journal.pulls[$0]! }
            run(0.3)
            return keys.indices.map { journal.pulls[keys[$0]]! > before[$0] + 2 }
        }
        run(0.1)
        precondition(reading() == [true, true], "A shown tab advances")
        journal.select!(1)
        run(0.1)
        precondition(reading() == [false, false], "A tab not shown reads no more entries")
        journal.write!()
        run(0.1)
        precondition(reading() == [false, false], "Nor after its parent is evaluated again")
        journal.select!(0)
        run(0.1)
        precondition(reading() == [true, true], "A tab shown again advances again")
    }

    private static func pause() {
        let journal = Journal()
        let window = mount(Pausing(journal: journal))
        defer { window.isHidden = true; window.rootViewController = nil }
        run(0.2)
        let shown = journal.dates["pause"]!.last!
        let runs = journal.count("pause")
        precondition(runs > 2, "The running timeline advances")
        // Rendered at once, so no update comes between the reading and the pause.
        journal.pause!(true)
        window.layoutIfNeeded()
        run(0.2)
        let paused = journal.dates["pause"]!.dropFirst(runs)
        precondition(!paused.isEmpty && paused.allSatisfy { $0 == shown }, "A pause keeps the shown date")
        journal.pause!(false)
        run(0.2)
        precondition(journal.dates["pause"]!.last! > shown, "A resumed timeline advances")
    }

    private static func mount(_ view: some View) -> UIWindow {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        return window
    }

    private static func run(_ seconds: TimeInterval) {
        let end = Date().addingTimeInterval(seconds)
        while Date() < end {
            _ = RunLoop.main.run(mode: .default, before: end)
        }
    }

    private static func all(_ view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap { all($0) }
    }
}
