// SPDX-License-Identifier: Apache-2.0
// The cells, headers, footers and texts of the lazy grids in the picture of a session (docs/spec/SwiftUI/LazyGrids.md).
import Foundation
import SwiftUI
import UIKit

private extension View {
    /// Logs where a part stands: its name and its frame in the window.
    func placed(_ name: String) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.onAppear {
                    let frame = proxy.frame(in: .global)
                    print("frame \(name) \(frame.minX) \(frame.minY) \(frame.width) \(frame.height)")
                    fflush(nil)
                }
            }
        }
    }
}

private let red = Color(red: 1, green: 0, blue: 0)
private let green = Color(red: 0, green: 1, blue: 0)
private let blue = Color(red: 0, green: 0, blue: 1)
private let yellow = Color(red: 1, green: 1, blue: 0)

private struct Root: View {
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVGrid(columns: [GridItem(.fixed(60)), GridItem(.fixed(60))], spacing: 6, pinnedViews: .sectionHeaders) {
                    Section {
                        red.frame(height: 30).placed("VRed")
                        green.frame(height: 30).placed("VGreen")
                        Text("Wm").frame(width: 60, height: 30).placed("VText")
                    } header: {
                        Text("Head").frame(maxWidth: .infinity).frame(height: 24).background(blue).placed("VHeader")
                    } footer: {
                        yellow.frame(height: 16).placed("VFooter")
                    }
                }
            }
            .frame(width: 300, height: 160)
            ScrollView(.horizontal) {
                LazyHGrid(rows: [GridItem(.fixed(40)), GridItem(.fixed(40))], spacing: 6) {
                    Section {
                        red.frame(width: 50).placed("HRed")
                        green.frame(width: 50).placed("HGreen")
                        Text("Wm").frame(width: 50, height: 40).placed("HText")
                    } header: {
                        blue.frame(width: 24).placed("HHeader")
                    } footer: {
                        yellow.frame(width: 16).placed("HFooter")
                    }
                }
            }
            .frame(width: 300, height: 200)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

@main private struct LazyGridPictureApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
