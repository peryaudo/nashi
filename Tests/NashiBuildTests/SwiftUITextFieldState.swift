// SPDX-License-Identifier: Apache-2.0
// One section per run: a field in a List over several passes, a vertical field's scrolling and border,
// and the search trigger of `onSubmit` (docs/spec/SwiftUI/TextFields.md).
import SwiftUI
import UIKit

@MainActor private final class Journal {
    var text = ""
    var focus: (() -> Void)?
    var focused: (() -> Bool)?

    var binding: Binding<String> {
        Binding(get: { MainActor.assumeIsolated { self.text } },
                set: { value in MainActor.assumeIsolated { self.text = value } })
    }
}

private struct Listed: View {
    let journal: Journal
    @FocusState private var focused: Bool
    var body: some View {
        journal.focus = { focused = true }
        journal.focused = { focused }
        return List {
            TextField("Typed", text: journal.binding).focused($focused)
            Text("Below \(journal.text)")
        }
    }
}

@main @MainActor struct TextFieldState {
    static func main() {
        switch CommandLine.arguments.dropFirst().first {
        case "list": list()
        case "vertical": vertical()
        case "bordered": bordered()
        case "search-text": mounted(Color.red.searchable(text: .constant("")).onSubmit {}) { _, _ in }
        case "search-action": mounted(Color.red.searchable(text: .constant("")).onSubmit(of: .search) {}) { _, _ in }
        default: preconditionFailure("name a section")
        }
    }

    private static func list() {
        let journal = Journal()
        mounted(Listed(journal: journal)) { window, settle in
            journal.focus?()
            settle()
            for (typed, whole) in [("a", "a"), ("b", "ab")] {
                let field: UITextField = only(window)
                precondition(field.isFirstResponder, "no focus before " + typed)
                field.insertText(typed)
                settle()
                precondition(journal.text == whole, "binding: " + journal.text)
                precondition(journal.focused?() == true, "the state lost the focus after " + typed)
            }
            let field: UITextField = only(window)
            precondition(field.isFirstResponder && field.text == "ab", "after two insertions")
        }
    }

    private static func vertical() {
        let journal = Journal()
        journal.text = "1\n2\n3"
        mounted(TextField("Notes", text: journal.binding, axis: .vertical).frame(height: 50)) { window, settle in
            let area: UITextView = only(window)
            precondition(area.bounds.height == 50, "height \(area.bounds.height)")
            precondition(caret(area) == nil, "an insertion point without the focus")
            _ = area.becomeFirstResponder()
            settle()
            for (typed, lines) in [("", 3), ("\n4", 4)] {
                area.insertText(typed)
                settle()
                guard let shown = caret(area) else { preconditionFailure("no insertion point") }
                // Lines are 22 points high; the view shows the end of them.
                precondition(shown.minY == CGFloat(lines - 1) * 22 - (CGFloat(lines) * 22 - 50) - 1,
                             "insertion point at \(shown)")
                precondition(shown.size == CGSize(width: 2, height: 24), "insertion point of \(shown.size)")
            }
        }
    }

    private static func bordered() {
        mounted(VStack {
            TextField("One", text: .constant(""), axis: .vertical)
            TextField("Two", text: .constant("a\nb"), axis: .vertical)
        }.textFieldStyle(.roundedBorder).frame(width: 200)) { window, _ in
            let areas: [UITextView] = all(window)
            // The view is as high as its lines, 6 points in from each side of the field.
            let sizes = areas.map(\.bounds.size).sorted { $0.height < $1.height }
            precondition(sizes == [CGSize(width: 188, height: 22), CGSize(width: 188, height: 44)], "sizes \(sizes)")
        }
    }

    // The visible view of the recorded insertion point's width inside `view`, in its coordinates.
    private static func caret(_ view: UIView) -> CGRect? {
        var pending = view.subviews
        while let part = pending.popLast() {
            if part.isHidden { continue }
            if part.frame.width == 2 { return part.convert(part.bounds, to: view) }
            pending.append(contentsOf: part.subviews)
        }
        return nil
    }

    private static func all<T: UIView>(_ view: UIView) -> [T] {
        ((view as? T).map { [$0] } ?? []) + view.subviews.flatMap { all($0) as [T] }
    }

    private static func only<T: UIView>(_ view: UIView) -> T {
        let found: [T] = all(view)
        precondition(found.count == 1, "\(found.count) of \(T.self)")
        return found[0]
    }

    private static func mounted<V: View>(_ root: V, check: (UIWindow, () -> Void) -> Void) {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: root)
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        func settle() {
            window.layoutIfNeeded()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
            window.layoutIfNeeded()
        }
        settle()
        check(window, settle)
    }
}
