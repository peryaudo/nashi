// SPDX-License-Identifier: Apache-2.0
// An app of the item UIKit/StatusBarContrast: each tap on Next puts other content under the status bar
// and, a while later, writes the state's number, so that the screen is pictured after the system has
// settled on the look of the status bar.

import UIKit

func rgb(_ value: Int) -> UIColor {
    UIColor(red: CGFloat(value >> 16 & 255) / 255, green: CGFloat(value >> 8 & 255) / 255,
            blue: CGFloat(value & 255) / 255, alpha: 1)
}

enum Content {
    case solid(Int)
    case gradient
    case strip(ground: Int, strip: Int)
    case scrolled(page: Int)
    case navigation(bar: Int?, ground: Int)
}

let states: [(UIUserInterfaceStyle, Content)] =
    [0xffffff, 0xb0b0b0, 0x909090, 0x808080, 0x707070, 0x606060, 0x404040, 0x000000].map { (.light, .solid($0)) }
    + [0x000000, 0x404040, 0x707070, 0x808080, 0x909090, 0xb0b0b0, 0xffffff].map { (.dark, .solid($0)) }
    + [0x5856d6, 0xfffacc, 0xff0000, 0x00ff00, 0x0000ff].map { (.light, .solid($0)) }
    + [(.light, .gradient),
       (.light, .strip(ground: 0xffffff, strip: 0x000000)),
       (.dark, .strip(ground: 0x000000, strip: 0xffffff))]
    + [0, 1, 2, 1, 0].map { (.light, .scrolled(page: $0)) }
    + [(.light, .navigation(bar: 0x5856d6, ground: 0xffffff)),
       (.light, .navigation(bar: nil, ground: 0x000000))]

final class Screen: UIViewController {
    let label = UILabel()
    let nextButton = UIButton(type: .system)
    let under = UIView()
    var scroll: UIScrollView?
    var index = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        under.frame = view.bounds
        view.addSubview(under)
        nextButton.setTitle("Next", for: .normal)
        nextButton.setTitleColor(.black, for: .normal)
        nextButton.backgroundColor = .white
        nextButton.frame = CGRect(x: view.bounds.midX - 60, y: view.bounds.midY - 22, width: 120, height: 44)
        nextButton.addAction(UIAction { [weak self] _ in self?.advance() }, for: .touchUpInside)
        view.addSubview(nextButton)
        label.textColor = .black
        label.backgroundColor = .white
        label.textAlignment = .center
        label.frame = CGRect(x: view.bounds.midX - 60, y: view.bounds.midY + 40, width: 120, height: 30)
        view.addSubview(label)
    }

    func block(_ frame: CGRect, _ color: Int, in parent: UIView) {
        let block = UIView(frame: frame)
        block.backgroundColor = rgb(color)
        parent.addSubview(block)
    }

    func show(_ content: Content) {
        loadViewIfNeeded()
        if case .scrolled = content {} else {
            under.subviews.forEach { $0.removeFromSuperview() }
            under.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
            scroll = nil
        }
        let bounds = view.bounds
        switch content {
        case .solid(let color):
            view.backgroundColor = rgb(color)
        case .gradient:
            let gradient = CAGradientLayer()
            gradient.frame = bounds
            gradient.colors = [rgb(0x000000).cgColor, rgb(0xffffff).cgColor]
            gradient.startPoint = CGPoint(x: 0, y: 0.5)
            gradient.endPoint = CGPoint(x: 1, y: 0.5)
            under.layer.addSublayer(gradient)
        case .strip(let ground, let strip):
            view.backgroundColor = rgb(ground)
            block(CGRect(x: 0, y: 0, width: 130, height: 54), strip, in: under)
        case .scrolled(let page):
            if scroll == nil {
                under.subviews.forEach { $0.removeFromSuperview() }
                let scroll = UIScrollView(frame: bounds)
                scroll.contentInsetAdjustmentBehavior = .never
                scroll.contentSize = CGSize(width: bounds.width, height: bounds.height * 3)
                for (place, color) in [0xffffff, 0x808080, 0x000000].enumerated() {
                    block(bounds.offsetBy(dx: 0, dy: bounds.height * CGFloat(place)), color, in: scroll)
                }
                under.addSubview(scroll)
                self.scroll = scroll
            }
            scroll?.setContentOffset(CGPoint(x: 0, y: bounds.height * CGFloat(page)), animated: false)
        case .navigation(_, let ground):
            view.backgroundColor = rgb(ground)
        }
    }

    func advance() {
        let number = index + 1
        guard number < states.count, label.text == "s\(index)" else { return }
        (UIApplication.shared.delegate as! AppDelegate).show(number)
    }

    func settle() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { self.label.text = "s\(self.index)" }
    }
}

final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    var screen = Screen()

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        self.window = window
        window.rootViewController = screen
        window.makeKeyAndVisible()
        show(0)
        return true
    }

    func show(_ number: Int) {
        guard let window else { return }
        let (style, content) = states[number]
        window.overrideUserInterfaceStyle = style
        if case .navigation(let bar, _) = content {
            screen = Screen()
            screen.title = "Bar"
            let navigation = UINavigationController(rootViewController: screen)
            if let bar {
                let appearance = UINavigationBarAppearance()
                appearance.configureWithOpaqueBackground()
                appearance.backgroundColor = rgb(bar)
                navigation.navigationBar.standardAppearance = appearance
                navigation.navigationBar.scrollEdgeAppearance = appearance
            }
            window.rootViewController = navigation
        }
        screen.index = number
        screen.show(content)
        screen.settle()
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppDelegate.self))
