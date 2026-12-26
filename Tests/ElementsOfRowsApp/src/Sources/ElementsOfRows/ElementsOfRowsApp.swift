// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

// The accessibility elements of groups holding colors and shapes, and of list rows holding more than texts.
// One page of cases at a time; "Next" shows the following one. Each page prints every object of its windows
// that is an element or lists elements, with what a client reads from it.

@MainActor
enum ElementLog {
    static func line(_ text: String) {
        print("NASHI_AX: \(text)")
        fflush(nil)
    }

    static func schedule(_ page: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            MainActor.assumeIsolated { dump(page) }
        }
    }

    #if !canImport(Glibc)
    private static func dump(_ page: Int) {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        for (index, window) in windows.enumerated() { walk(window, "p\(page) w\(index)", depth: 0) }
        line("p\(page) end")
    }

    private static func walk(_ object: NSObject, _ path: String, depth: Int) {
        if depth > 60 { return }
        let listed = object.accessibilityElements
        let identifier = read(object, #selector(getter: UIView.accessibilityIdentifier))
        if object.isAccessibilityElement || listed != nil || identifier?.isEmpty == false
            || object.accessibilityLabel != nil {
            let frame = object.accessibilityFrame
            let actions = object.accessibilityCustomActions?.map(\.name) ?? []
            line("\(path) view=\(object is UIView) element=\(object.isAccessibilityElement)"
                + " label=\(quoted(object.accessibilityLabel)) value=\(quoted(object.accessibilityValue))"
                + " hint=\(quoted(object.accessibilityHint)) id=\(quoted(identifier))"
                + " traits=\(object.accessibilityTraits.rawValue) container=\(object.accessibilityContainerType.rawValue)"
                + " listed=\(listed?.count ?? -1) actions=\(actions)"
                + String(format: " frame=%.3f,%.3f,%.3f,%.3f", frame.minX, frame.minY, frame.width, frame.height))
        }
        if let listed {
            for (index, child) in listed.enumerated() {
                if let child = child as? NSObject { walk(child, "\(path).e\(index)", depth: depth + 1) }
            }
        } else {
            let count = object.accessibilityElementCount()
            if count != NSNotFound && count > 0 && count < 1000 {
                for index in 0..<count {
                    if let child = object.accessibilityElement(at: index) as? NSObject {
                        walk(child, "\(path).c\(index)", depth: depth + 1)
                    }
                }
            }
        }
        if let view = object as? UIView {
            for (index, child) in view.subviews.enumerated() { walk(child, "\(path).\(index)", depth: depth + 1) }
        }
    }

    private static func read(_ object: NSObject, _ selector: Selector) -> String? {
        guard object.responds(to: selector) else { return nil }
        return object.perform(selector)?.takeUnretainedValue() as? String
    }

    private static func quoted(_ text: String?) -> String { text.map { "'\($0)'" } ?? "nil" }
    #else
    private static func dump(_ page: Int) {}
    #endif
}

// An image that is not made from a symbol name.
@MainActor
private func picture() -> Image {
    Image(uiImage: UIGraphicsImageRenderer(size: CGSize(width: 16, height: 16)).image { context in
        UIColor.black.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
    })
}

@MainActor
private func button(_ title: String) -> some View { Button(action: {}) { Text(title) } }

@MainActor
private func toggle(_ title: String) -> some View { Toggle(isOn: .constant(true)) { Text(title) }.frame(width: 160) }

@MainActor
private func slider() -> some View { Slider(value: .constant(0.25)).frame(width: 160) }

@MainActor
private func segments() -> some View {
    Picker("picker", selection: .constant(0)) {
        Text("one").tag(0)
        Text("two").tag(1)
    }
    .pickerStyle(.segmented)
    .frame(width: 160)
}

// The seven writes a group is put under.
@MainActor
private func write(_ content: some View, _ kind: Int, _ n: Int) -> AnyView {
    switch kind {
    case 0: return AnyView(content.accessibilityLabel("L\(n)"))
    case 1: return AnyView(content.accessibilityAddTraits(.isHeader))
    case 2: return AnyView(content.accessibilityHidden(true))
    case 3: return AnyView(content.accessibilityIdentifier("I\(n)"))
    case 4: return AnyView(content.accessibilityElement(children: .ignore))
    case 5: return AnyView(content.accessibilityElement(children: .contain))
    default: return AnyView(content.accessibilityElement(children: .combine))
    }
}

// Pages 1 to 4: an image, a symbol, an image with a text, an image with a button.
@MainActor
private func content(_ kind: Int, _ n: Int) -> AnyView {
    switch kind {
    case 0: return AnyView(picture())
    case 1: return AnyView(Image(systemName: "star"))
    case 2: return AnyView(HStack(spacing: 4) {
        picture()
        Text("t\(n)")
    })
    default: return AnyView(HStack(spacing: 4) {
        picture()
        button("b\(n)")
    })
    }
}

@MainActor
private func shape(_ kind: Int) -> AnyView {
    switch kind {
    case 0: return AnyView(Color.red)
    case 1: return AnyView(RoundedRectangle(cornerRadius: 4).fill(Color.teal))
    default: return AnyView(Circle().fill(Color.yellow))
    }
}

// The seven writes on the shape behind the content, then beside it.
@MainActor
private func cell(_ kind: Int, _ column: Int, _ line: Int) -> some View {
    let n = column * 14 + line
    let group = line < 7
        ? AnyView(ZStack {
            shape(column).frame(width: 80, height: 30)
            content(kind, n)
        })
        : AnyView(HStack(spacing: 4) {
            shape(column).frame(width: 20, height: 20)
            content(kind, n)
        })
    return write(group, line % 7, n).frame(width: 130, height: 38)
}

// One column a shape: a color, a rounded rectangle, a circle.
@MainActor
private func groups(_ kind: Int) -> some View {
    HStack(alignment: .top, spacing: 0) {
        ForEach(0..<3) { column in
            VStack(spacing: 4) {
                ForEach(0..<14) { line in cell(kind, column, line) }
            }
        }
    }
}

private enum Placement { case inside, whole, elsewhere }

// A write on a part inside a row, or on the whole row.
@MainActor
private func inner(_ content: some View, _ placement: Placement, _ label: String) -> AnyView {
    placement == .inside ? AnyView(content.accessibilityLabel(label)) : AnyView(content)
}

@MainActor
private func outer(_ content: some View, _ placement: Placement, _ label: String) -> AnyView {
    placement == .whole ? AnyView(content.accessibilityLabel(label)) : AnyView(content)
}

@MainActor @ViewBuilder
private func rows(_ placement: Placement) -> some View {
    outer(HStack {
        inner(picture(), placement, "in1")
        Text("a1")
        Text("a2")
    }, placement, "row1")
    outer(inner(picture(), placement, "in2"), placement, "row2")
    outer(HStack {
        inner(Text("c1"), placement, "in3")
        Spacer()
        Toggle(isOn: .constant(true)) { EmptyView() }.frame(width: 64)
    }, placement, "row3")
    outer(HStack {
        inner(button("d1"), placement, "in4")
        Spacer()
        button("d2")
    }, placement, "row4")
    outer(HStack {
        inner(Image(systemName: "star"), placement, "in5")
        Text("e1")
        Spacer()
        Image(systemName: "chevron.right")
    }, placement, "row5")
    outer(NavigationLink {
        Text("destination")
    } label: {
        HStack {
            picture()
            inner(Text("f1"), placement, "in6")
            Text("f2")
        }
    }, placement, "row6")
    outer(Button(action: {}) {
        HStack {
            picture()
            inner(Text("g1"), placement, "in7")
            Text("g2")
        }
    }, placement, "row7")
    Section {
        Text("h1")
    } header: {
        outer(HStack {
            picture()
            inner(Text("head"), placement, "in8")
        }, placement, "row8")
    }
}

// Pages 5 to 10: a plain list, then a grouped form.
@MainActor
private func listPage(_ placement: Placement, form: Bool) -> some View {
    VStack(spacing: 4) {
        if placement == .elsewhere {
            Text("outside").accessibilityLabel("elsewhere")
        } else {
            Text("outside")
        }
        NavigationStack {
            if form {
                Form { rows(placement) }
            } else {
                List { rows(placement) }.listStyle(.plain)
            }
        }
    }
}

@MainActor
private func shortList(_ name: String) -> some View {
    List {
        Text("\(name) first")
        HStack {
            picture()
            Text("\(name) second")
        }
    }
    .listStyle(.plain)
    .frame(height: 88)
}

// Page 11: writes on a list.
@MainActor
private func wholeLists() -> some View {
    VStack(spacing: 4) {
        shortList("k1").accessibilityLabel("list label")
        shortList("k2").accessibilityValue("list value")
        shortList("k3").accessibilityAddTraits(.isHeader)
        shortList("k4").accessibilityHidden(true)
        shortList("k5").accessibilityElement(children: .contain)
        shortList("k6").accessibilityElement(children: .combine)
        shortList("k7").accessibilityElement(children: .ignore)
    }
}

@MainActor
private func shortStack(_ name: String) -> some View {
    NavigationStack {
        VStack {
            Text("\(name) text")
            HStack {
                Color.red.frame(width: 20, height: 20)
                picture()
            }
        }
    }
    .frame(height: 88)
}

// Page 12: writes on a navigation stack.
@MainActor
private func wholeStacks() -> some View {
    VStack(spacing: 4) {
        shortStack("s1").accessibilityLabel("stack label")
        shortStack("s2").accessibilityValue("stack value")
        shortStack("s3").accessibilityAddTraits(.isHeader)
        shortStack("s4").accessibilityHidden(true)
        shortStack("s5").accessibilityElement(children: .contain)
        shortStack("s6").accessibilityElement(children: .combine)
        shortStack("s7").accessibilityElement(children: .ignore)
    }
}

// Page 13: writes on content that gives a list several rows.
@MainActor
private func manyRows() -> some View {
    List {
        ForEach(0..<2) { Text("each \($0)") }.accessibilityLabel("each label")
        ForEach(0..<2) { index in
            HStack {
                picture()
                Text("combined \(index)")
            }
        }
        .accessibilityElement(children: .combine)
        Group {
            Text("group first")
            Text("group second")
        }
        .accessibilityAddTraits(.isHeader)
        Section {
            Text("section first")
            picture()
        } header: {
            Text("section head")
        }
        .accessibilityValue("section value")
        Section {
            Text("hidden first")
        } header: {
            Text("hidden head")
        }
        .accessibilityHidden(true)
        Section {
            Text("plain row")
        } header: {
            HStack {
                Text("button head")
                Spacer()
                button("edit")
            }
        }
        ForEach(0..<1) { Text("identified \($0)") }.accessibilityIdentifier("each identifier")
    }
    .listStyle(.plain)
}

// Page 14: other layouts beside those above.
@MainActor
private func others() -> some View {
    VStack(spacing: 4) {
        segments().disabled(true).accessibilityLabel("disabled picker")
        segments().accessibilityValue("picker value")
        segments().accessibilityAddTraits(.isHeader)
        HStack {
            Text("x1")
            Text("x2")
            Color.red.frame(width: 20, height: 20)
        }
        .accessibilityLabel("two beside")
        HStack {
            Color.red.frame(width: 20, height: 20)
            toggle("x3")
        }
        .accessibilityLabel("color toggle")
        HStack {
            Color.red.frame(width: 20, height: 20)
            slider()
        }
        .accessibilityLabel("color slider")
        HStack {
            Color.red.frame(width: 20, height: 20)
            ProgressView()
        }
        .accessibilityLabel("color progress")
        HStack {
            Color.red.frame(width: 20, height: 20)
            segments()
        }
        .accessibilityLabel("color picker")
        others2()
    }
}

@MainActor @ViewBuilder
private func others2() -> some View {
    HStack {
        Text("")
        Text("x4")
    }
    .accessibilityLabel("empty beside")
    Button(action: {}) {
        HStack {
            Circle().frame(width: 20, height: 20)
            Text("x5")
        }
    }
    .accessibilityHint("shape button")
    Button(action: {}) { toggle("x6") }.accessibilityHint("control button")
    HStack {
        Text("x7").accessibilityAddTraits(.isSelected)
        button("x8")
    }
    .accessibilityElement(children: .combine)
    HStack {
        Text("x9").accessibilityAddTraits(.isHeader)
        slider()
    }
    .accessibilityElement(children: .combine)
    HStack {
        ProgressView()
        Text("x10")
    }
    .accessibilityElement(children: .combine)
    HStack {
        segments()
        Text("x11")
    }
    .accessibilityElement(children: .combine)
    Group {
        Text("x12")
        Text("x13")
    }
    .accessibilityElement(children: .combine)
    HStack {
        EmptyView().accessibilityElement(children: .combine)
        Text("x14")
    }
}

@MainActor
private func imageRow(_ name: String) -> some View {
    HStack {
        picture()
        Text("\(name) first")
        Text("\(name) second")
    }
}

// Page 15: the other writes on whole rows.
@MainActor
private func writtenRows() -> some View {
    List {
        imageRow("w1").accessibilityElement(children: .combine)
        imageRow("w2").accessibilityElement(children: .contain)
        imageRow("w3").accessibilityElement(children: .ignore)
        imageRow("w4").accessibilityHidden(true)
        imageRow("w5").accessibilityAddTraits(.isButton)
        imageRow("w6").accessibilityIdentifier("w6 identifier")
        HStack {
            button("w7")
            Spacer()
            button("w8")
        }
        .accessibilityElement(children: .combine)
        HStack {
            Text("w9")
            Spacer()
            toggle("w10")
        }
        .accessibilityElement(children: .combine)
        HStack {
            Color.red.frame(width: 20, height: 20)
            Text("w11")
        }
        .accessibilityElement(children: .combine)
        HStack {
            picture()
            Text("w12").accessibilityHidden(true)
        }
        Button(action: {}) { imageRow("w13") }.accessibilityHint("w13 hint")
    }
    .listStyle(.plain)
}

// Page 16: rows of other content, with a write elsewhere only.
@MainActor
private func otherRows() -> some View {
    VStack(spacing: 4) {
        Text("outside").accessibilityLabel("elsewhere")
        List {
            HStack {
                Text("v1")
                slider()
            }
            HStack {
                Text("v2")
                Spacer()
                ProgressView()
            }
            HStack {
                picture()
                TextField("v3", text: .constant("typed"))
            }
            HStack {
                Circle().frame(width: 20, height: 20)
                Text("v4")
            }
            Color.red.frame(height: 20)
            HStack {
                segments()
                Text("v5")
            }
            HStack {
                Text("v6")
                Spacer()
                Text("v7")
            }
            ProgressView()
            slider()
            TextField("v8", text: .constant(""))
            Section {
                Text("v9")
            } header: {
                HStack {
                    toggle("v10")
                    picture()
                }
            }
        }
        .listStyle(.plain)
    }
}

@MainActor
private func page(_ number: Int) -> AnyView {
    switch number {
    case 1...4: return AnyView(groups(number - 1))
    case 5: return AnyView(listPage(.inside, form: false))
    case 6: return AnyView(listPage(.whole, form: false))
    case 7: return AnyView(listPage(.elsewhere, form: false))
    case 8: return AnyView(listPage(.inside, form: true))
    case 9: return AnyView(listPage(.whole, form: true))
    case 10: return AnyView(listPage(.elsewhere, form: true))
    case 11: return AnyView(wholeLists())
    case 12: return AnyView(wholeStacks())
    case 13: return AnyView(manyRows())
    case 14: return AnyView(others())
    case 15: return AnyView(writtenRows())
    case 16: return AnyView(otherRows())
    default: return AnyView(EmptyView())
    }
}

struct Pages: View {
    @State private var number = 1

    var body: some View {
        VStack(spacing: 4) {
            Button(action: { number += 1 }) { Text("Next") }
                .frame(height: 44)
            // A view of its own width, so that every page differs in structure.
            Slider(value: .constant(0)).frame(width: 60 + CGFloat(number) * 4)
            page(number)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onAppear { ElementLog.schedule(number) }
        .onChange(of: number) { ElementLog.schedule(number) }
    }
}

@main
struct ElementsOfRowsApp: App {
    var body: some Scene {
        WindowGroup {
            Pages()
        }
    }
}
