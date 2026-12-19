// SPDX-License-Identifier: Apache-2.0
import TrialViews

enum LoadPhase {
    case idle, loading, ready(String), failed
}

struct Frame: ViewModifier {
    let title: String
    @Environment(\.heading) private var heading
    @State private var decorated = false

    init(title: String) { self.title = title }

    func body(content: ModifierContent) -> some View {
        let tag = decorated ? heading + ":" + title : title
        Label("<" + tag + ">")
        content
        Label("</" + tag + ">")
    }

    func toggleDecoration() { decorated.toggle() }
}

struct Detail: View {
    @Binding var expanded: Bool
    let subtitle: String?

    var body: some View {
        Label(expanded ? "open" : "closed")
        subtitle.map { Label(":" + $0) }
        if expanded {
            Label("+")
        }
    }

    func toggle() { expanded.toggle() }
}

struct Catalog: View {
    @Environment(\.heading) private var heading
    @Environment(\.showBadge) private var showBadge
    @State private var phase: LoadPhase = .idle
    @State private var expanded = false

    var body: some View {
        content.modifier(Frame(title: heading)).modifier(Frame(title: "root"))
    }

    @ViewBuilder private var content: some View {
        switch phase {
        case .idle: Label("idle")
        case .loading: Label("loading")
        case .ready(let name):
            Label(name)
            if showBadge && !expanded {
                Label("*")
            } else {
                Label("-")
            }
            detail
        case .failed: Label("failed")
        }
    }

    private var detail: Detail { Detail(expanded: $expanded, subtitle: "info") }
    func update(_ phase: LoadPhase) { self.phase = phase }
    func toggleDetail() { detail.toggle() }
}

@main
struct Trial {
    @MainActor
    static func main() async {
        let catalog = Catalog()
        let checks: [(LoadPhase, String)] = [
            (.idle, "idle"), (.loading, "loading"), (.ready("item"), "item*closed:info"),
            (.failed, "failed")
        ]
        for (phase, expected) in checks {
            catalog.update(phase)
            check(catalog.render(), "<root><Library>" + expected + "</Library></root>")
        }
        catalog.update(.ready("item"))
        await Task { @MainActor in catalog.toggleDetail() }.value
        check(catalog.render(), "<root><Library>item-open:info+</Library></root>")
        let flag = State(wrappedValue: false)
        check(Detail(expanded: flag.projectedValue, subtitle: nil).render(), "closed")
        check(Group().render(), "")
        check(Group(Label("1"), Label("2"), Label("3")).render(), "123")
        let frame = Frame(title: "detail")
        let framed = Label("item").modifier(frame)
        check(framed.render(), "<detail>item</detail>")
        frame.toggleDecoration()
        check(framed.render(), "<Library:detail>item</Library:detail>")
        print("all 10 checks passed")
    }

    static func check(_ actual: String, _ expected: String) {
        precondition(actual == expected, "expected \(expected), got \(actual)")
        print("pass: \(actual)")
    }
}
