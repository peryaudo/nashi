// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit

private let names = ["archivebox", "archivebox.fill", "arrow.backward", "arrow.clockwise", "arrow.down",
                     "arrow.down.circle", "arrow.down.circle.fill", "ant", "applewatch", "1.circle.fill"]

/// The resident size of this process in MB.
private func resident() -> Int {
    guard let text = try? String(contentsOfFile: "/proc/self/statm", encoding: .utf8),
          let pages = Int(text.split(separator: " ")[1]) else { fatalError("cannot read /proc/self/statm") }
    return pages * Int(sysconf(Int32(_SC_PAGESIZE))) / 1_048_576
}

/// The bitmaps the layers below `layer` show.
private func bitmaps(below layer: CALayer) -> [AnyObject] {
    let own = layer.contents.map { [$0 as AnyObject] } ?? []
    return own + (layer.sublayers ?? []).flatMap(bitmaps)
}

/// Symbol picture `index`: each has a color of its own, so no two are alike.
private func symbol(_ index: Int) -> Image { Image(systemName: names[index % names.count]) }

private func color(_ index: Int) -> Color {
    Color(red: Double(index % 250) / 250, green: Double(index / 250) / 20, blue: 0.5)
}

@MainActor private final class Screen {
    private let window = UIWindow(frame: UIScreen.main.bounds)
    private let host = UIHostingController(rootView: AnyView(EmptyView()))

    init() {
        window.rootViewController = host
        window.makeKeyAndVisible()
    }

    /// Shows `view` in place of what was shown, and answers the bitmaps on the screen.
    @discardableResult func show(_ view: some View) -> [AnyObject] {
        autoreleasepool {
            host.rootView = AnyView(view)
            window.layoutIfNeeded()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.001))
            return bitmaps(below: window.layer)
        }
    }
}

@main @MainActor struct SymbolMemory {
    static func main() {
        switch CommandLine.arguments.dropFirst().first {
        case "bounded": bounded()
        case "again": again()
        default: fatalError("give bounded or again")
        }
    }

    /// 2000 pictures, plain and resizable in turn, then 200 resizable ones in a large frame.
    static func bounded() {
        let screen = Screen()
        let font = Font.system(size: 100)
        var early: Int?, most = 0
        for index in 0..<2200 {
            let image = symbol(index)
            let shown: [AnyObject]
            if index >= 2000 {
                shown = screen.show(image.resizable().foregroundStyle(color(index)).frame(width: 300, height: 300))
            } else if index % 2 == 0 {
                shown = screen.show(image.font(font).foregroundStyle(color(index)))
            } else {
                shown = screen.show(image.resizable().font(font).foregroundStyle(color(index)).fixedSize())
            }
            precondition(shown.count == 1, "picture \(index) shows \(shown.count) bitmaps")
            if index == 199 { early = resident() }
            if index > 199 && index % 20 == 19 { most = max(most, resident()) }
        }
        screen.show(EmptyView())
        guard let early else { fatalError("the 200th picture was not reached") }
        most = max(most, resident())
        precondition(most - early <= 128, "resident size grew from \(early) MB at the 200th picture to \(most) MB")
    }

    /// A screen of symbols, shown again after another screen: the same bitmaps.
    static func again() {
        let screen = Screen()
        let symbols = VStack {
            ForEach(0..<names.count, id: \.self) { index in
                HStack {
                    symbol(index).font(.system(size: 30))
                    symbol(index).resizable().frame(width: 40, height: 40)
                    symbol(index).resizable().font(.system(size: 20)).fixedSize()
                }
            }
        }
        let first = screen.show(symbols)
        precondition(first.count == 3 * names.count, "the screen shows \(first.count) bitmaps")
        precondition(screen.show(EmptyView()).isEmpty, "the empty screen shows bitmaps")
        let second = screen.show(symbols)
        precondition(second.count == first.count, "the screen shown again shows \(second.count) bitmaps")
        let anew = second.filter { bitmap in !first.contains { $0 === bitmap } }
        precondition(anew.isEmpty, "\(anew.count) symbols were drawn anew")
    }
}
