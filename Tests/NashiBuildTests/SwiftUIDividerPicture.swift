// SPDX-License-Identifier: Apache-2.0
// A horizontal and a vertical divider over white in the picture of a session
// (docs/spec/SwiftUI/Appearance.md, "`Divider` over three grounds").
import SwiftUI

private struct Root: View {
    var body: some View {
        // Each line is centered in an even height or width, which puts it between two pixels.
        VStack(spacing: 0) {
            Color.white.frame(height: 100)
            VStack { Divider() }.frame(width: 200, height: 100)
            HStack { Divider() }.frame(width: 200, height: 100)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.white)
        .ignoresSafeArea()
    }
}

@main private struct DividerPictureApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
