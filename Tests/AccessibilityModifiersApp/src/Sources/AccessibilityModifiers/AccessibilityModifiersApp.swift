// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

// One page of accessibility modifier cases at a time; "Next" shows the following one. Each page prints every
// object of its windows that is an element or lists elements, with what a client reads from it.

private let modal = 7

private let traitList: [AccessibilityTraits] = [
    .allowsDirectInteraction, .causesPageTurn, .isButton, .isHeader, .isImage, .isKeyboardKey, .isLink,
    .isModal, .isSearchField, .isSelected, .isStaticText, .isSummaryElement, .isToggle, .playsSound,
    .startsMediaSession, .updatesFrequently, .isTabBar,
]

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

#if !canImport(Glibc)
private struct Box: UIViewRepresentable {
    let element: Bool

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .systemTeal
        if element {
            view.isAccessibilityElement = true
            view.accessibilityLabel = "built"
            view.accessibilityValue = "made"
            view.accessibilityTraits = .button
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}
#else
private struct Box: View {
    let element: Bool
    var body: some View { Color(UIColor.gray) }
}
#endif

@MainActor
private func button(_ title: String, _ action: @escaping @MainActor () -> Void = {}) -> some View {
    Button(action: action) { Text(title) }
}

// The target declares no image by symbol name.
@MainActor
private func star() -> Image {
    #if !canImport(Glibc)
    return Image(systemName: "star")
    #else
    return Image(uiImage: picture())
    #endif
}

// An image that is not made from a symbol name.
@MainActor
private func picture() -> UIImage {
    UIGraphicsImageRenderer(size: CGSize(width: 20, height: 20)).image { context in
        UIColor.black.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
    }
}

@MainActor
private func row(_ content: some View) -> some View { content.frame(width: 300, height: 30) }

@MainActor
private func toggle(_ title: String) -> some View { Toggle(isOn: .constant(true)) { Text(title) } }

@MainActor
private func slider() -> some View { Slider(value: .constant(0.25)) }

@MainActor
private func swatch() -> some View { Color.red.frame(width: 60, height: 20) }

@MainActor
private func pair(_ first: String, _ second: String) -> some View {
    VStack(spacing: 0) {
        Text(first)
        Text(second)
    }
}

@MainActor
private func controls() -> some View {
    VStack(spacing: 0) {
        toggle("first").accessibilityValue("one")
        slider().accessibilityLabel("second")
    }
    .frame(width: 260)
}

@MainActor
private func all(_ content: some View, _ name: String) -> some View {
    content
        .accessibilityLabel("L \(name)")
        .accessibilityValue("V \(name)")
        .accessibilityHint("H \(name)")
        .accessibilityIdentifier("I \(name)")
        .accessibilityAddTraits(.isHeader)
}

@MainActor
private func page(_ number: Int) -> AnyView {
    switch number {
    case 1:
        return AnyView(VStack(spacing: 4) {
            row(Text("plain text"))
            row(star())
            row(swatch())
            row(Rectangle().frame(width: 60, height: 20))
            pair("stack one", "stack two")
            row(button("plain button"))
            row(toggle("plain toggle"))
            row(slider())
        })
    case 2:
        return AnyView(VStack(spacing: 4) {
            row(all(Text("text"), "text"))
            row(all(star(), "image"))
            row(all(swatch(), "color"))
            row(all(Rectangle().frame(width: 60, height: 20), "shape"))
            all(pair("stack one", "stack two"), "stack")
            row(all(button("button"), "button"))
            row(all(toggle("toggle"), "toggle"))
            row(all(slider(), "slider"))
        })
    case 3:
        return AnyView(VStack(spacing: 4) {
            row(Box(element: true))
            row(all(Box(element: true), "element box"))
            row(all(Box(element: false), "bare box"))
            row(Box(element: false).accessibilityLabel("bare label"))
            row(Box(element: false).accessibilityValue("bare value"))
            row(Box(element: false).accessibilityAddTraits(.isHeader))
            row(Box(element: true).accessibilityHidden(true))
            row(Box(element: true).accessibilityRemoveTraits(.isButton))
            row(Box(element: true).accessibilityElement(children: .ignore))
        })
    case 4:
        return AnyView(VStack(spacing: 4) {
            row(swatch().accessibilityLabel("color label"))
            row(swatch().accessibilityValue("color value"))
            row(swatch().accessibilityHint("color hint"))
            row(swatch().accessibilityIdentifier("color identifier"))
            row(swatch().accessibilityAddTraits(.isHeader))
            row(swatch().accessibilityLabel(""))
            row(swatch().accessibilityElement())
            row(swatch().accessibilityHidden(false))
            row(swatch().accessibilityRemoveTraits(.isImage))
        })
    case 5:
        return AnyView(VStack(spacing: 8) {
            pair("a1", "a2").accessibilityLabel("stack label")
            pair("b1", "b2").accessibilityValue("stack value")
            pair("c1", "c2").accessibilityHint("stack hint")
            pair("d1", "d2").accessibilityIdentifier("stack identifier")
            pair("e1", "e2").accessibilityAddTraits(.isHeader)
            controls().accessibilityLabel("controls label")
            controls().accessibilityIdentifier("controls identifier")
            controls().accessibilityAddTraits(.isHeader)
        })
    case 6:
        return AnyView(VStack(spacing: 4) {
            row(Text("t1").accessibilityLabel("text label"))
            row(Text("t2").accessibilityValue("text value"))
            row(Text("t3").accessibilityHint("text hint"))
            row(Text("t4").accessibilityIdentifier("text identifier"))
            row(Text("t5").accessibilityAddTraits(.isHeader))
            row(button("b1").accessibilityLabel("button label"))
            row(button("b2").accessibilityValue("button value"))
            row(button("b3").accessibilityHint("button hint"))
            row(button("b4").accessibilityIdentifier("button identifier"))
            row(button("b5").accessibilityAddTraits(.isHeader))
            row(star().accessibilityLabel("image label"))
            row(star().accessibilityIdentifier("image identifier"))
        })
    case 7:
        return AnyView(VStack(spacing: 4) {
            row(toggle("g1").accessibilityLabel("toggle label"))
            row(toggle("g2").accessibilityValue("toggle value"))
            row(toggle("g3").accessibilityHint("toggle hint"))
            row(toggle("g4").accessibilityIdentifier("toggle identifier"))
            row(toggle("g5").accessibilityAddTraits(.isHeader))
            row(slider().accessibilityLabel("slider label"))
            row(slider().accessibilityValue("slider value"))
            row(slider().accessibilityHint("slider hint"))
            row(slider().accessibilityIdentifier("slider identifier"))
            row(slider().accessibilityAddTraits(.isHeader))
        })
    case 8:
        return AnyView(VStack(spacing: 4) {
            row(toggle("w1").accessibilityLabel("inner").accessibilityLabel("outer"))
            row(toggle("w2").accessibilityValue("inner").accessibilityValue("outer"))
            row(toggle("w3").accessibilityHint("inner").accessibilityHint("outer"))
            row(toggle("w4").accessibilityIdentifier("inner").accessibilityIdentifier("outer"))
            row(toggle("w5").accessibilityLabel("inner").padding(1).accessibilityLabel("outer"))
            row(toggle("w6").accessibilityLabel(""))
            row(toggle("w7").accessibilityValue(""))
            row(toggle("w8").accessibilityLabel("inner").accessibilityLabel(""))
            row(Text("w9").accessibilityLabel(""))
            row(Text("w10").accessibilityLabel("inner").accessibilityLabel("outer"))
            row(Text("w11").accessibilityIdentifier("inner").padding(1).accessibilityIdentifier("outer"))
        })
    case 9:
        let count = 3
        let variable = "variable string"
        let substring = "a substring here".dropFirst(2).prefix(9)
        return AnyView(VStack(spacing: 4) {
            row(Text("s1").accessibilityLabel("count \(count)"))
            row(Text("s2").accessibilityLabel(variable))
            row(Text("s3").accessibilityLabel(substring))
            row(Text("s4").accessibilityLabel(Text("styled").bold()))
            row(Text("s5").accessibilityLabel(LocalizedStringResource("resource label")))
            row(Text("s6").accessibilityLabel(Text(verbatim: "**verbatim**")))
            row(Text("s7").accessibilityLabel("**markdown**"))
            row(toggle("s8").accessibilityValue("count \(count)"))
            row(toggle("s9").accessibilityValue(variable))
            row(toggle("s10").accessibilityValue(Text("styled").bold()))
            row(toggle("s11").accessibilityValue(LocalizedStringResource("resource value")))
            row(Text("s12").accessibilityHint("count \(count)"))
            row(Text("s13").accessibilityHint(variable))
            row(Text("s14").accessibilityHint(Text("styled").bold()))
            row(Text("s15").accessibilityHint(LocalizedStringResource("resource hint")))
        })
    case 10:
        return AnyView(VStack(spacing: 0) {
            ForEach(0..<16) { row in
                let index = row < modal ? row : row + 1
                Text("T\(index)").frame(width: 300, height: 24).accessibilityAddTraits(traitList[index])
            }
        })
    case 11:
        return AnyView(VStack(spacing: 0) {
            ForEach(0..<16) { row in
                let index = row < modal ? row : row + 1
                button("B\(index)").frame(width: 300, height: 24).accessibilityAddTraits(traitList[index])
            }
        })
    case 12:
        return AnyView(VStack(spacing: 4) {
            row(button("r1").accessibilityRemoveTraits(.isButton))
            row(Text("r2").accessibilityRemoveTraits(.isStaticText))
            row(Text("r3").accessibilityAddTraits(.isHeader).accessibilityRemoveTraits(.isHeader))
            row(Text("r4").accessibilityRemoveTraits(.isHeader).accessibilityAddTraits(.isHeader))
            row(Text("r5").accessibilityAddTraits(.isHeader).accessibilityAddTraits(.isHeader))
            row(button("r6").accessibilityRemoveTraits(.isButton).accessibilityAddTraits(.isButton))
            row(button("r7").accessibilityAddTraits(.isButton).accessibilityRemoveTraits(.isButton))
            row(toggle("r8").accessibilityRemoveTraits(.isToggle))
            row(toggle("r9").accessibilityRemoveTraits(.isButton))
            row(toggle("r10").accessibilityRemoveTraits([.isButton, .isToggle]))
            row(slider().accessibilityRemoveTraits(.isButton))
            row(Text("r12").accessibilityAddTraits([.isHeader, .isLink, .isSelected]))
            row(Text("r13").accessibilityAddTraits([]))
            pair("r14", "r15").accessibilityAddTraits(.isHeader).accessibilityRemoveTraits(.isStaticText)
        })
    case 13:
        return AnyView(VStack(spacing: 4) {
            row(Text("h1").accessibilityHidden(true))
            pair("h2", "h3").accessibilityHidden(true)
            VStack(spacing: 0) {
                Text("h4").accessibilityHidden(false)
                Text("h5")
            }
            .accessibilityHidden(true)
            row(Text("h6").accessibilityHidden(true).accessibilityHidden(false))
            row(Text("h7").accessibilityHidden(false).accessibilityHidden(true))
            row(button("h8").accessibilityHidden(true).accessibilityLabel("hidden button"))
            row(toggle("h9").accessibilityHidden(true))
            row(slider().accessibilityHidden(true))
            row(star().accessibilityHidden(true))
            row(swatch().accessibilityLabel("hidden color").accessibilityHidden(true))
            VStack(spacing: 0) {
                Text("h10").accessibilityHidden(true)
                Text("h11")
            }
        })
    case 14:
        return AnyView(VStack(spacing: 8) {
            controls().accessibilityElement(children: .ignore)
            controls().accessibilityElement()
            controls().accessibilityElement(children: .ignore).accessibilityLabel("after")
            controls().accessibilityLabel("before").accessibilityElement(children: .ignore)
            row(toggle("leaf").accessibilityElement(children: .ignore))
            pair("i1", "i2").accessibilityElement(children: .ignore)
            row(Text("i3").accessibilityElement(children: .ignore))
            pair("i4", "i5").accessibilityElement(children: .ignore).accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("ignored identifier").accessibilityValue("ignored value")
        })
    case 15:
        return AnyView(VStack(spacing: 8) {
            controls().accessibilityElement(children: .combine)
            pair("c1", "c2").accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                Text("c3")
                button("c4")
            }
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                star()
                Text("c5")
            }
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                Text("c6")
                toggle("c7")
            }
            .frame(width: 260)
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                Text("c8").accessibilityValue("v8").accessibilityHint("h8").accessibilityAddTraits(.isHeader)
                Text("c9").accessibilityValue("v9").accessibilityHint("h9").accessibilityIdentifier("i9")
            }
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                button("c10")
                button("c11")
            }
            .accessibilityElement(children: .combine)
        })
    case 16:
        return AnyView(VStack(spacing: 8) {
            VStack { Text("n1") }.accessibilityElement(children: .combine)
            VStack { button("n2") }.accessibilityElement(children: .combine)
            row(swatch().accessibilityElement(children: .combine))
            row(Text("n3").accessibilityElement(children: .combine))
            VStack(spacing: 0) {
                Text("n4").accessibilityHidden(true)
                Text("n5")
            }
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                button("n6").accessibilityHidden(true)
                Text("n7")
            }
            .accessibilityElement(children: .combine)
            pair("n8", "n9").accessibilityElement(children: .combine).accessibilityLabel("relabelled")
            pair("n10", "n11").accessibilityLabel("labelled first").accessibilityElement(children: .combine)
            row(Box(element: true).accessibilityElement(children: .combine))
        })
    case 17:
        return AnyView(VStack(spacing: 8) {
            controls().accessibilityElement(children: .contain)
            controls().accessibilityElement(children: .contain).accessibilityLabel("container label")
                .accessibilityValue("container value").accessibilityHint("container hint")
                .accessibilityIdentifier("container identifier").accessibilityAddTraits(.isHeader)
            VStack { Text("k1") }.accessibilityElement(children: .contain)
            row(swatch().accessibilityElement(children: .contain))
            row(Text("k2").accessibilityElement(children: .contain))
            pair("k3", "k4").accessibilityElement(children: .contain)
            row(Box(element: true).accessibilityElement(children: .contain))
        })
    case 18:
        return AnyView(VStack(spacing: 8) {
            pair("f1", "f2").accessibilityElement(children: .combine).padding(20)
            pair("f3", "f4").accessibilityElement(children: .combine).offset(x: 30, y: 5)
            row(swatch().accessibilityLabel("padded color").padding(7))
            List {
                Text("f5").accessibilityLabel("in list")
                pair("f6", "f7").accessibilityElement(children: .combine)
                pair("f8", "f9").accessibilityElement(children: .contain)
            }
            .frame(height: 240)
        })
    case 22:
        return AnyView(VStack(spacing: 4) {
            row(Text("m1").accessibilityAddTraits(.isModal))
        })
    case 23:
        return AnyView(VStack(spacing: 8) {
            VStack(spacing: 0) {
                Text("x1")
                slider()
            }
            .frame(width: 260)
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                button("x2")
                slider()
            }
            .frame(width: 260)
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                toggle("x3")
                toggle("x4")
            }
            .frame(width: 260)
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                star().accessibilityLabel("x5")
                Text("x6")
            }
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                Text("x7")
                Text("x8")
                button("x9")
                button("x10")
            }
            .accessibilityElement(children: .combine)
        })
    case 24:
        return AnyView(VStack(spacing: 4) {
            row(button("d1").disabled(true).accessibilityAddTraits(.isHeader))
            row(toggle("d2").disabled(true).accessibilityAddTraits(.isHeader))
            row(slider().disabled(true).accessibilityLabel("d3"))
            row(Image(uiImage: picture()))
            row(Image(uiImage: picture()).accessibilityLabel("d4"))
            row(VStack { button("d5").accessibilityLabel("d6"); Text("d7") }.accessibilityElement(children: .contain))
            row(Text("d8").accessibilityAddTraits(.isImage).accessibilityRemoveTraits(.isImage))
            row(star().accessibilityRemoveTraits(.isImage).accessibilityLabel("d9"))
            row(button("d10") {}.accessibilityElement(children: .ignore))
            VStack(spacing: 0) {
                button("d11")
                Text("d12")
            }
            .accessibilityLabel("d13")
        })
    case 25:
        return AnyView(NavigationStack {
            VStack(spacing: 4) {
                Text("n1").accessibilityLabel("navigation label")
                Text("n2")
                button("n3").accessibilityIdentifier("n3 identifier")
                toggle("n4").frame(width: 260)
                slider().accessibilityLabel("n5").frame(width: 260)
            }
            .navigationTitle("Title")
        })
    case 26:
        return AnyView(List {
            toggle("l1").accessibilityIdentifier("l1 identifier")
            button("l2").accessibilityLabel("row button")
            HStack {
                Text("l3")
                Text("l4").accessibilityLabel("trailing")
            }
            Text("l5")
            Section("Head") {
                NavigationLink("l6") { Text("l7") }.accessibilityLabel("row link")
                slider().accessibilityLabel("l8")
                Text("l9").accessibilityHidden(true)
            }
        }
        .accessibilityIdentifier("list identifier"))
    case 27:
        return AnyView(VStack(spacing: 8) {
            Button(action: {}) { pair("o1", "o2") }.accessibilityIdentifier("o identifier")
            Button(action: {}) { Image(uiImage: picture()) }.accessibilityLabel("image button")
            Button(action: {}) { Image(uiImage: picture()) }.accessibilityIdentifier("bare image button")
            Button(action: {}) {
                HStack {
                    Image(uiImage: picture())
                    Text("o3")
                }
            }
            .accessibilityAddTraits(.isHeader)
            Toggle(isOn: .constant(false)) { pair("o4", "o5") }.frame(width: 260).accessibilityIdentifier("o4 identifier")
            Text("o6").disabled(true).accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                slider()
                slider().accessibilityLabel("o7")
            }
            .frame(width: 260)
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                button("o8").disabled(true)
                Text("o9").accessibilityAddTraits(.isHeader)
            }
            .accessibilityElement(children: .combine)
            VStack(spacing: 0) {
                button("o10")
                Text("o11").accessibilityAddTraits(.isHeader)
            }
            .accessibilityElement(children: .combine)
        })
    case 28:
        return AnyView(VStack(spacing: 8) {
            Text("q1").accessibilityAddTraits(.isModal)
            Text("q2").accessibilityAddTraits(.isModal)
            Text("q3")
        })
    case 29:
        return AnyView(VStack(spacing: 6) {
            Text("y1").background(Color.red).accessibilityLabel("over background")
            Text("y2").background(Color.red).accessibilityIdentifier("y2 identifier")
            swatch().overlay(Text("y3")).accessibilityLabel("overlaid")
            VStack(spacing: 0) {
                swatch()
                swatch()
            }
            .accessibilityLabel("two colors")
            VStack(spacing: 0) {
                swatch()
                Text("y4")
            }
            .accessibilityValue("beside color")
            button("y5").background(Color.red).accessibilityLabel("button on color")
            VStack(spacing: 0) {
                Text("y6").accessibilityHidden(true)
                Text("y7")
            }
            .accessibilityHidden(false)
            VStack(spacing: 0) {
                Text("y8").accessibilityHidden(true)
            }
            .accessibilityHidden(false)
            Text("y9").accessibilityHidden(true).padding(1).accessibilityHidden(false)
            decorations()
            unanswered()
        })
    case 30:
        return AnyView(VStack(spacing: 8) {
            Picker("z1", selection: .constant(0)) {
                Text("z2").tag(0)
                Text("z3").tag(1)
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("picker label")
            ProgressView().accessibilityLabel("progress label")
            VStack(spacing: 0) {
                Text("z4").accessibilityAddTraits(.isModal)
                Text("z5")
            }
            .accessibilityElement(children: .combine)
            Text("z6")
            NavigationView {
                Text("z7").accessibilityLabel("view label")
            }
        })
    default:
        return AnyView(EmptyView())
    }
}

@MainActor @ViewBuilder
private func decorations() -> some View {
    Picker("y10", selection: .constant(0)) {
        Text("y11").tag(0)
        Text("y12").tag(1)
    }
    .pickerStyle(.segmented)
    .accessibilityLabel("picker label")
    ProgressView().accessibilityLabel("progress label")
    ProgressView()
    NavigationLink("y13") { Text("y14") }.accessibilityLabel("bare link")
    VStack(spacing: 0) {
        Text("y15")
        Text("y16")
    }
    .background(Color.red)
    .accessibilityElement(children: .combine)
    Text("y17").padding(4).background(Color.red).accessibilityElement(children: .combine)
    pair("y18", "y19").background(Color.red).accessibilityLabel("two on color")
}

// Cases the target is not asked for until they are recorded.
@MainActor @ViewBuilder
private func unanswered() -> some View {
    #if !canImport(Glibc)
    Picker("y20", selection: .constant(0)) {
        Text("y21").tag(0)
        Text("y22").tag(1)
    }
    .pickerStyle(.segmented)
    ProgressView().disabled(true)
    #endif
}

// Pages 19 to 21 are one view whose writes follow the page.
private struct Changing: View {
    let step: Int

    var body: some View {
        VStack(spacing: 4) {
            row(Text("u1").accessibilityLabel("label \(step)"))
            row(toggle("u2").accessibilityValue("value \(step)"))
            row(Text("u3").accessibilityAddTraits(step == 1 ? .isHeader : []))
            row(Text("u4").accessibilityHidden(step == 1))
            row(Text("u5").accessibilityHint("hint \(step)").accessibilityIdentifier("identifier \(step)"))
            pair("u6 \(step)", "u7").accessibilityElement(children: .combine)
        }
    }
}

// The pages the target's check asks to leave out; the oracle is given none.
private func next(after number: Int) -> Int {
    var skipped: [Int] = []
    #if canImport(Glibc)
    if let flag = CommandLine.arguments.firstIndex(of: "-skip"), flag + 1 < CommandLine.arguments.count {
        skipped = CommandLine.arguments[flag + 1].split(separator: ",").compactMap { Int($0) }
    }
    #endif
    var result = number + 1
    while skipped.contains(result) { result += 1 }
    return result
}

struct Pages: View {
    @State private var number = 1

    var body: some View {
        VStack(spacing: 4) {
            button("Next") { number = next(after: number) }
                .frame(height: 44)
            // A view of its own width, so that every page differs in structure.
            Slider(value: .constant(0)).frame(width: 60 + CGFloat(number) * 4)
            if number < 19 || number > 21 {
                page(number)
            } else {
                Changing(step: number - 19)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onAppear { ElementLog.schedule(number) }
        .onChange(of: number) { ElementLog.schedule(number) }
    }
}

@main
struct AccessibilityModifiersApp: App {
    var body: some Scene {
        WindowGroup {
            Pages()
        }
    }
}
