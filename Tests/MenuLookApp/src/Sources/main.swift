// SPDX-License-Identifier: Apache-2.0
// An app of the item SwiftUI/MenuLook: one menu to a screen, where its open look is recorded. The
// first item of each menu goes to the next screen, whose number stands at the bottom.
import SwiftUI

struct MenuLook: View {
    @State private var screen = 0

    var body: some View {
        ZStack {
            Color(.systemBackground)
            source
            Text("s\(screen)").position(x: 30, y: 852)
        }
        .ignoresSafeArea()
        .preferredColorScheme(screen == 12 ? .dark : .light)
    }

    private func advance() { screen += 1 }

    @ViewBuilder private var source: some View {
        switch screen {
        case 0: menu(x: 201, y: 100) { full }
        case 1: menu(x: 201, y: 437) { full }
        case 2: menu(x: 201, y: 800) { full }
        case 3: menu(x: 55, y: 241) { full }
        case 4: menu(x: 347, y: 241) { full }
        case 5: menu(x: 201, y: 100) { long }
        case 6: menu(x: 201, y: 241) { submenu }
        case 7: menu(x: 201, y: 241) { plain }
        case 8: menu(x: 201, y: 241) { oneIcon }
        case 9: menu(x: 201, y: 241) { subtitles }
        case 10:
            card.contextMenu { full }.position(x: 201, y: 241)
        case 11:
            card.contextMenu { full } preview: {
                Text("Preview").frame(width: 240, height: 160).background(Color.orange)
            }
            .position(x: 201, y: 241)
        default: menu(x: 201, y: 437) { full }
        }
    }

    private var card: some View {
        Text("Hold me").foregroundStyle(.white).frame(width: 160, height: 80).background(Color.blue)
    }

    private func menu<Items: View>(x: CGFloat, y: CGFloat, @ViewBuilder items: () -> Items) -> some View {
        Menu("Options", content: items).buttonStyle(.borderedProminent).position(x: x, y: y)
    }

    @ViewBuilder private var full: some View {
        Button("Copy", action: advance)
        Button("Share", systemImage: "square.and.arrow.up") {}
        Section("Manage") {
            Button("Rename") {}
            Menu("More") {
                Button("Archive") {}
                Button("Duplicate") {}
            }
        }
        Button("Delete", systemImage: "trash", role: .destructive) {}
    }

    @ViewBuilder private var long: some View {
        Button("Item 1", action: advance)
        ForEach(2..<21) { index in
            Button("Item \(index)") {}
        }
    }

    @ViewBuilder private var submenu: some View {
        Button("Copy") {}
        Menu("More") {
            Button("Archive", action: advance)
            Button("Duplicate", systemImage: "plus.square.on.square") {}
        }
        Button("Delete", role: .destructive) {}
    }

    @ViewBuilder private var plain: some View {
        Button("Copy", action: advance)
        Button("Share") {}
        Section("Manage") {
            Button("Rename") {}
        }
        Button("Delete", role: .destructive) {}
    }

    @ViewBuilder private var oneIcon: some View {
        Button("Copy", action: advance)
        Button("Paste") {}
        Divider()
        Button("Share", systemImage: "square.and.arrow.up") {}
        Button("Print") {}
        Divider()
        Button("Info") {}
        Button("Help") {}
    }

    @ViewBuilder private var subtitles: some View {
        Button(action: advance) {
            Text("Copy")
            Text("Copies the item")
        }
        Button {} label: {
            Image(systemName: "star")
            Text("Star")
            Text("Marks the item")
        }
        Divider()
        Button("Move") {}.disabled(true)
        Button("Lock", systemImage: "lock") {}.disabled(true)
        Button("Remove", systemImage: "trash", role: .destructive) {}.disabled(true)
    }
}

struct MenuLookApp: App {
    var body: some Scene {
        WindowGroup { MenuLook() }
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
MenuLookApp.main()
