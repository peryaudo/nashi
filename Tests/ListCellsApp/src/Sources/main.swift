// SPDX-License-Identifier: Apache-2.0
// An app of the item SwiftUI/ListCells: which cells a list has, hides and uses again as it scrolls.
// Buttons scroll the list by a little and by one screen, with UIKit's animation, so that the offsets between
// are passed as they are under a finger. The log says which rows the app sees appear and disappear.
import SwiftUI
import UIKit

@MainActor private func scrollView(in view: UIView) -> UIScrollView? {
    if let scroll = view as? UIScrollView { return scroll }
    for child in view.subviews {
        if let scroll = scrollView(in: child) { return scroll }
    }
    return nil
}

/// Scrolls the list by `screens` of its height and `points`, and stops at the content's ends.
@MainActor private func scroll(screens: CGFloat, points: CGFloat = 0) {
    let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
    guard let list = windows.lazy.compactMap({ scrollView(in: $0) }).first else {
        print("Cells: no scroll view")
        return
    }
    let inset = list.adjustedContentInset
    let page = list.bounds.height - inset.top - inset.bottom
    let end = list.contentSize.height - list.bounds.height + inset.bottom
    let y = min(end, max(-inset.top, list.contentOffset.y + screens * page + points))
    list.setContentOffset(CGPoint(x: 0, y: y), animated: true)
}

struct CellsList: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 40) {
                Button("Nudge") { scroll(screens: 0, points: 100) }
                Button("Down") { scroll(screens: 1) }
                Button("Up") { scroll(screens: -1) }
            }
            .frame(height: 44)
            List(0..<48, id: \.self) { index in
                Text("Row \(index)")
                    .onAppear { print("Cells: appear \(index)") }
                    .onDisappear { print("Cells: disappear \(index)") }
            }
        }
    }
}

struct ListCellsApp: App {
    var body: some Scene {
        WindowGroup { CellsList() }
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
ListCellsApp.main()
