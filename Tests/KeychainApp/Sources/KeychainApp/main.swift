// SPDX-License-Identifier: Apache-2.0

// Looks for, adds, reads and deletes a generic password of its own and logs each status, then
// leaves one behind, which the next recording must not find (oracle/README.md, "The keychain").

import Foundation
import Security
import UIKit

func line(_ value: String) {
    print("NASHI_LAUNCH: " + value)
    fflush(nil)
}

let item: [String: Any] = [
    kSecClass as String: kSecClassGenericPassword,
    kSecAttrService as String: "org.nashi.KeychainApp",
    kSecAttrAccount as String: "account",
]

func add() -> OSStatus {
    var attributes = item
    attributes[kSecValueData as String] = Data("secret".utf8)
    return SecItemAdd(attributes as CFDictionary, nil)
}

func read() -> String {
    var query = item
    query[kSecReturnData as String] = true
    var found: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &found)
    let data = (found as? Data).map { String(decoding: $0, as: UTF8.self) } ?? "-"
    return "\(status) \(data)"
}

class KeychainDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        self.window = window
        window.makeKeyAndVisible()
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        line("read before add \(read())")
        line("add \(add())")
        line("read \(read())")
        line("delete \(SecItemDelete(item as CFDictionary))")
        line("read after delete \(read())")
        line("add to leave \(add())")
        print("NASHI_LAUNCH_ACTIVE")
        fflush(nil)
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(KeychainDelegate.self))
