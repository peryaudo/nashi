// SPDX-License-Identifier: Apache-2.0
// The same text in a font of iOS asked for by name (UIKit, Core Text, SwiftUI) and in the system
// font, each in a band of its own (test_build.py, test_named_system_font_picture).

import CoreText
import SwiftUI
import UIKit

private let name = "HiraMaruProN-W4"
private let sample = "まる Maru"

final class LineView: UIView {
    override func draw(_ rect: CGRect) {
        let font = CTFontCreateWithName(name as CFString, 30, nil)
        precondition(CTFontCopyPostScriptName(font) as String == name)
        precondition(CTFontCopyFamilyName(font) as String == "Hiragino Maru Gothic ProN")
        precondition(CTFontCopyFullName(font) as String == "Hiragino Maru Gothic ProN W4")
        let line = CTLineCreateWithAttributedString(NSAttributedString(
            string: sample, attributes: [.font: font as Any, .foregroundColor: UIColor.black]))
        let context = UIGraphicsGetCurrentContext()!
        context.textMatrix = .identity
        context.translateBy(x: 0, y: bounds.height)
        context.scaleBy(x: 1, y: -1)
        context.textPosition = CGPoint(x: 0, y: 20)
        CTLineDraw(line, context)
    }
}

final class Delegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        controller.view.backgroundColor = .white

        let named = UIFont(name: name, size: 30)!
        precondition(named.fontName == name && named.familyName == "Hiragino Maru Gothic ProN")
        precondition(UIFont(name: name.lowercased(), size: 30)?.fontName == name)
        precondition(UIFont(name: "NashiNoSuchFont-W4", size: 30) == nil)

        for (y, font) in [(CGFloat(100), named), (180, UIFont.systemFont(ofSize: 30))] {
            let field = UITextField(frame: CGRect(x: 20, y: y, width: 360, height: 60))
            field.font = font
            field.textColor = .black
            field.text = sample
            controller.view.addSubview(field)
        }
        let line = LineView(frame: CGRect(x: 20, y: 260, width: 360, height: 60))
        line.backgroundColor = .white
        controller.view.addSubview(line)

        let hosting = UIHostingController(rootView: Text(sample).font(.custom(name, fixedSize: 30))
            .foregroundStyle(Color.black))
        hosting.view.frame = CGRect(x: 0, y: 340, width: 402, height: 60)
        controller.addChild(hosting)
        controller.view.addSubview(hosting.view)

        // HelveticaNeue, whose substitute lacks kana: the system font's fallback serves them.
        let neue = UIFont(name: "Helvetica Neue", size: 30)!
        precondition(neue.fontName == "HelveticaNeue")
        precondition(UIFont(name: ".AppleSystemUIFont", size: 30)!.familyName == ".AppleSystemUIFont")
        let field = UITextField(frame: CGRect(x: 20, y: 420, width: 360, height: 60))
        field.font = neue
        field.textColor = .black
        field.text = sample
        controller.view.addSubview(field)

        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
