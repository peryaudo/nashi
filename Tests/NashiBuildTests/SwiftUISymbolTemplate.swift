// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

// A resized symbol under a red foreground style; the Python test runs one case at a time.
@main @MainActor struct SymbolTemplate {
    static func main() {
        let symbol = UIImage(systemName: "star")!
        let image: Image
        switch CommandLine.arguments.dropFirst().first {
        case "template": image = Image(uiImage: symbol).renderingMode(.template)
        case "automatic": image = Image(uiImage: symbol)
        case "original": image = Image(uiImage: symbol).renderingMode(.original)
        case "nil": image = Image(uiImage: symbol).renderingMode(nil)
        case "always-template-original":
            image = Image(uiImage: symbol.withRenderingMode(.alwaysTemplate)).renderingMode(.original)
        default: preconditionFailure("unknown case")
        }
        let host = UIHostingController(rootView: image.resizable().frame(width: 40, height: 40).foregroundStyle(.red))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
    }
}
