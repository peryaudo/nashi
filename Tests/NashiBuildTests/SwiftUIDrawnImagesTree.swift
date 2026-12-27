// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

@main @MainActor
private struct DrawnImagesTree {
    enum Placement: CaseIterable {
        case alone, listRow, tabContent
    }

    enum Change: CaseIterable {
        case image, scheme, tint
    }

    static func main() {
        let images = [swatch(inset: 0), swatch(inset: 4)]
        for placement in Placement.allCases {
            func screen(_ change: Change? = nil, drawsImage: Bool = true) -> AnyView {
                let schemeTint = Color(uiColor: UIColor { traits in
                    traits.userInterfaceStyle == .dark ? .blue : .red
                })
                let tint: Color = change == .tint ? .green : schemeTint
                let swatch = Group {
                    if drawsImage {
                        Image(uiImage: images[change == .image ? 1 : 0])
                            .renderingMode(.template)
                            .foregroundStyle(.tint)
                    } else {
                        Color.clear
                    }
                }
                .frame(width: 24, height: 24)
                let content: AnyView
                switch placement {
                case .alone:
                    content = AnyView(swatch)
                case .listRow:
                    content = AnyView(List {
                        swatch
                        Text("Second row")
                    })
                case .tabContent:
                    content = AnyView(TabView {
                        Tab("First", systemImage: "star") { swatch }
                        Tab("Second", systemImage: "gear") { Text("Second tab") }
                    })
                }
                return AnyView(content.tint(tint).environment(\.colorScheme, change == .scheme ? .dark : .light))
            }

            let (window, host) = show(screen())
            func verify(_ change: Change? = nil) -> Data {
                let drawn = picture(window)
                let (reference, _) = show(screen(change, drawsImage: false))
                precondition(tree(window) == tree(reference), "\(placement), \(String(describing: change)): window tree differs")
                precondition(drawn != picture(reference), "\(placement): image did not draw")
                reference.isHidden = true
                window.makeKeyAndVisible()
                return drawn
            }

            let original = verify()
            for change in Change.allCases {
                host.rootView = screen(change)
                let updated = verify(change)
                precondition(updated != original, "\(placement), \(change): change did not draw")
                let (fresh, _) = show(screen(change))
                precondition(updated == picture(fresh), "\(placement), \(change): updated and freshly drawn bytes differ")
                fresh.isHidden = true
                window.makeKeyAndVisible()
                host.rootView = screen()
                precondition(verify() == original, "\(placement), \(change): restored bytes differ")
            }
            window.isHidden = true
        }
    }

    static func swatch(inset: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = UIScreen.main.scale
        let rect = CGRect(x: 0, y: 0, width: 24, height: 24)
        return UIGraphicsImageRenderer(size: rect.size, format: format).image { context in
            UIColor.black.setFill()
            context.fill(rect.insetBy(dx: inset, dy: inset))
        }
    }

    static func show(_ content: AnyView) -> (UIWindow, UIHostingController<AnyView>) {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
        let host = UIHostingController(rootView: content)
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        return (window, host)
    }

    static func tree(_ view: UIView) -> String {
        let name = view is UIImageView ? "UIImageView" : String(reflecting: type(of: view))
        return "\(name) \(view.frame)(" + view.subviews.map(tree).joined(separator: ",") + ")"
    }

    static func picture(_ window: UIWindow) -> Data {
        window.layoutIfNeeded()
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in
            precondition(window.drawHierarchy(in: window.bounds, afterScreenUpdates: true))
        }.pngData()!
    }
}
