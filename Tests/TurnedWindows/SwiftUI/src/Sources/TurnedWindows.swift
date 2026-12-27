// SPDX-License-Identifier: Apache-2.0
import UIKit
import UserNotifications

final class TrialController: UIViewController {
    private let ready = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        ready.frame = CGRect(x: 80, y: 90, width: 240, height: 40)
        view.addSubview(ready)
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("--ask") {
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
                DispatchQueue.main.async {
                    self.ready.text = granted ? "Notifications allowed" : "Notifications refused"
                }
            }
        } else if arguments.contains("--delay") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                self.ready.text = "Ready"
            }
        } else {
            ready.text = "Ready"
        }
    }
}

import SwiftUI

struct TrialView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> TrialController { TrialController() }
    func updateUIViewController(_ controller: TrialController, context: Context) {}
}

@main
struct TurnedWindows: App {
    var body: some Scene { WindowGroup { TrialView() } }
}
