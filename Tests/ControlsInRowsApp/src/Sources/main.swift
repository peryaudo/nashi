// SPDX-License-Identifier: Apache-2.0
// An app of the item SwiftUI/ControlsInRows: controls in the rows of a form and of a plain list,
// in the window, lower in a stack, in a sheet and in a pushed page, scrolled off and back.
// A menu picker is left out: the target has no menu style.
import SwiftUI

struct Rows: View {
    @State private var volume = 0.3
    @State private var level = 0.7
    @State private var on = false
    @State private var beside = true
    @State private var name = ""
    @State private var other = "text"
    @State private var secret = "pw"
    @State private var hidden = ""
    @State private var choice = 1
    @State private var second = 0

    var body: some View {
        TextField("Name", text: $name).id("top")
        Toggle("Switch", isOn: $on)
        Slider(value: $volume)
        HStack {
            Text("Slide")
            Slider(value: $level)
        }
        Toggle(isOn: $beside) { EmptyView() }
        HStack {
            Text("Field")
            TextField("Other", text: $other)
        }
        SecureField("Secret", text: $secret)
        HStack {
            Text("Hidden")
            SecureField("Word", text: $hidden)
        }
        Picker("Choice", selection: $choice) {
            Text("One").tag(0)
            Text("Two").tag(1)
        }
        .pickerStyle(.segmented)
        HStack {
            Text("Second")
            Picker("Second", selection: $second) {
                Text("A").tag(0)
                Text("B").tag(1)
            }
            .pickerStyle(.segmented)
        }
        ProgressView()
        HStack {
            Text("Busy")
            ProgressView()
        }
        ForEach(0..<20) { index in
            Text("Row \(index)")
        }
        Text("Bottom").id("bottom")
    }
}

// The buttons stand above the list, so they stay while it scrolls.
struct Scrolled<Content: View>: View {
    let go: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Button { proxy.scrollTo("bottom", anchor: .bottom) } label: { Text("down").frame(width: 100, height: 44) }
                    Button { proxy.scrollTo("top", anchor: .top) } label: { Text("up").frame(width: 100, height: 44) }
                    Button(action: go) { Text("go").frame(width: 100, height: 44) }
                }
                content()
            }
        }
    }
}

struct Root: View {
    @State private var screen = 0
    @State private var path = [1]

    var body: some View {
        switch screen {
        case 0:
            Form {
                Button("go") { screen = 1 }
                Rows()
            }
        case 1:
            List {
                Button("go") { screen = 2 }
                Rows()
            }
            .listStyle(.plain)
        case 2:
            Scrolled(go: { screen = 3 }) { Form { Rows() } }
        case 3:
            Scrolled(go: { screen = 4 }) { List { Rows() }.listStyle(.plain) }
        case 4:
            NavigationStack(path: $path) {
                Text("Root page")
                    .navigationDestination(for: Int.self) { _ in
                        Scrolled(go: { screen = 5 }) { Form { Rows() } }
                    }
            }
        default:
            // The last screen: nothing takes the sheet away again.
            Text("Behind the sheet")
                .sheet(isPresented: .constant(true)) {
                    Scrolled(go: {}) { Form { Rows() } }
                        .interactiveDismissDisabled()
                }
        }
    }
}

struct ControlsInRowsApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
ControlsInRowsApp.main()
