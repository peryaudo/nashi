// SPDX-License-Identifier: Apache-2.0
// Rounded fields and secure fields at fixed frames, for measurements on the screen's picture.
import UIKit

@MainActor
final class FieldsController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.overrideUserInterfaceStyle = .light
        view.backgroundColor = .white
        let other = UIColor(red: 0.2, green: 0.5, blue: 0.8, alpha: 1)

        // Empty rounded fields: light over white and blue, then dark over black and blue.
        for (style, top, base) in [(UIUserInterfaceStyle.light, 70.0, UIColor.white), (.dark, 200.0, .black)] {
            let panel = UIView(frame: CGRect(x: 0, y: top, width: 402, height: 120))
            panel.overrideUserInterfaceStyle = style
            panel.backgroundColor = base
            view.addSubview(panel)
            let tinted = UIView(frame: CGRect(x: 210, y: 0, width: 192, height: 120))
            tinted.backgroundColor = other
            panel.addSubview(tinted)
            for x in [20.0, 230.0] {
                for (y, enabled) in [(10.0, true), (60.0, false)] {
                    let field = UITextField(frame: CGRect(x: x, y: y, width: 150, height: 40))
                    field.borderStyle = .roundedRect
                    field.isEnabled = enabled
                    panel.addSubview(field)
                }
            }
        }

        // Secure fields without a border, six characters each.
        func secure(_ y: Double, _ height: Double, _ size: Double, _ color: UIColor, _ style: UITextField.BorderStyle) {
            let field = UITextField(frame: CGRect(x: 20, y: y, width: 300, height: height))
            field.borderStyle = style
            field.font = .systemFont(ofSize: size)
            field.textColor = color
            field.isSecureTextEntry = true
            field.text = "abcdef"
            view.addSubview(field)
        }
        secure(340, 40, 17, .black, .none)
        secure(390, 60, 34, .black, .none)
        secure(460, 80, 51, .black, .none)
        secure(560, 40, 17, .red, .none)
        secure(620, 40, 17, .black, .roundedRect)
    }
}

@MainActor
final class FieldLookAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = FieldsController()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(FieldLookAppDelegate.self))
