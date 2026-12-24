# SPDX-License-Identifier: Apache-2.0
"""`nashi permission`, `nashi clock advance` and `nashi notification tap` on a running app."""
import contextlib
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import time
import unittest

import test_build
from test_build import HANG_LIMIT, REPOSITORY

APP = """import Foundation
import UIKit
import UserNotifications

let logLock = NSLock()

func note(_ line: String) {
    logLock.lock()
    defer { logLock.unlock() }
    let text = (try? String(contentsOfFile: %(log)s, encoding: .utf8)) ?? ""
    try! (text + line + "\\n").write(toFile: %(log)s, atomically: true, encoding: .utf8)
}

func add(_ identifier: String, _ seconds: TimeInterval, repeats: Bool = false) {
    let content = UNMutableNotificationContent()
    content.title = identifier
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: repeats)
    UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
}

func report(_ label: String) {
    let center = UNUserNotificationCenter.current()
    center.getNotificationSettings { settings in
        let status = settings.authorizationStatus.rawValue
        let alert = settings.alertSetting.rawValue
        let badge = settings.badgeSetting.rawValue
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let pending = requests.map(\\.identifier).joined(separator: ",")
            UNUserNotificationCenter.current().getDeliveredNotifications { notifications in
                let delivered = notifications.map(\\.request.identifier).joined(separator: ",")
                note("\\(label) status=\\(status) alert=\\(alert) badge=\\(badge) pending=\\(pending) delivered=\\(delivered)")
            }
        }
    }
}

class NotificationDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    let watcher = Watcher()
    let asyncResponder = AsyncResponder()
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        self.window = window
        window.makeKeyAndVisible()
        let mode = CommandLine.arguments.dropFirst().first
        if mode == "late" {
            // The center is first asked for in applicationDidEnterBackground's later work.
            note("launched")
            return true
        }
        let center = UNUserNotificationCenter.current()
        if mode == "provisional" {
            center.delegate = asyncResponder
            center.requestAuthorization(options: [.provisional]) { granted, error in
                note("answered granted=\\(granted) error=\\(error == nil ? "none" : "some")")
                add("quiet", 30)
                report("answered")
            }
            return true
        }
        center.delegate = watcher
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            note("answered granted=\\(granted) error=\\(error == nil ? "none" : "some")")
            report("answered")
        }
        add("later", 100)
        add("sooner", 30)
        add("often", 60, repeats: true)
        note("launched")
        return true
    }
    func applicationDidEnterBackground(_ application: UIApplication) {
        guard CommandLine.arguments.dropFirst().first == "late" else { return report("background") }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [watcher] in
            UNUserNotificationCenter.current().delegate = watcher
            add("late", 30)
            note("scheduled")
        }
    }
    func applicationDidBecomeActive(_ application: UIApplication) { note("active") }
}

// One delegate method in each spelling.
final class Watcher: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        note("present \\(notification.request.identifier)")
        return [.banner]
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping @Sendable () -> Void) {
        note("tapped \\(response.notification.request.identifier) \\(response.actionIdentifier)")
        completionHandler()
    }
}
// The other spelling of each method.
final class AsyncResponder: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping @Sendable (UNNotificationPresentationOptions) -> Void) {
        note("present \\(notification.request.identifier)")
        completionHandler([.list])
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        note("tapped async \\(response.notification.request.identifier) \\(response.actionIdentifier)")
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(NotificationDelegate.self))
"""


class LocalNotificationTests(unittest.TestCase):
    @contextlib.contextmanager
    def session(self, *arguments):
        """The app built and running; gives the `nashi` command and the reader of its log."""
        with tempfile.TemporaryDirectory(prefix="nashi-notifications-") as scratch:
            package = test_build.BuildTests.make_package(self, scratch)
            log = Path(scratch) / "notifications.log"
            (package / "Sources/MinimalApp/main.swift").write_text(APP % {"log": json.dumps(str(log))})

            def command(*arguments, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                return result.stdout + result.stderr

            def lines(last):
                deadline = time.monotonic() + HANG_LIMIT
                while not log.exists() or last not in log.read_text():
                    self.assertLess(time.monotonic(), deadline, log.read_text() if log.exists() else "no log")
                    time.sleep(0.05)
                found = log.read_text().splitlines()
                log.write_text("")
                return found

            command("build")
            command("run", *[part for argument in arguments for part in ("--arg", argument)])
            command("tree")
            try:
                yield command, lines, log
            finally:
                latest = package / ".nashi/sessions/latest"
                os.kill(int((latest / "pid").read_text()), signal.SIGKILL)

    def test_permission_clock_and_tap(self):
        with self.session() as (command, lines, log):
            self.assertEqual([line for line in lines("launched") if line != "active"], ["launched"])
            self.assertIn("unimplemented", command("permission", "camera", "grant", status=4))
            command("permission", "notifications", "grant")
            answered = lines("answered status=")
            self.assertIn("answered granted=true error=none", answered)
            self.assertIn("answered status=2 alert=2 badge=2 pending=later,sooner,often delivered=", answered)

            command("clock", "advance", "29")
            self.assertFalse(log.read_text())
            command("clock", "advance", "91")
            # By due time: 30, 60, 100, and the repeating request's second period at 120.
            self.assertEqual(log.read_text().splitlines(),
                             ["present sooner", "present often", "present later", "present often"])
            log.write_text("")

            self.assertIn("no notification to tap", command("notification", "tap", "absent", status=1))
            command("lifecycle", "background")
            self.assertEqual(lines("background status=")[-1],
                             "background status=2 alert=2 badge=2 pending=often delivered=sooner,later,often")
            command("notification", "tap", "sooner")
            tapped = lines("tapped")
            self.assertIn("active", tapped)
            self.assertEqual(tapped[-1], "tapped sooner com.apple.UNNotificationDefaultActionIdentifier")

            command("permission", "notifications", "deny")
            command("clock", "advance", "600")
            self.assertFalse(log.read_text())
            for value in ("0", "-1", "nan", "inf", "1e12"):
                command("clock", "advance", value, status=1)

    def test_deny_answers_a_waiting_request(self):
        with self.session() as (command, lines, log):
            lines("launched")
            command("permission", "notifications", "deny")
            answered = lines("answered status=")
            self.assertIn("answered granted=false error=none", answered)
            self.assertIn("answered status=1 alert=1 badge=1 pending=later,sooner,often delivered=", answered)
            command("clock", "advance", "120")
            self.assertEqual(log.read_text(), "")

    def test_provisional_and_the_async_tap(self):
        with self.session("provisional") as (command, lines, log):
            # No answer is given: provisional authorization does not wait for one.
            started = lines("answered status=")
            self.assertIn("answered granted=true error=none", started)
            self.assertIn("answered status=3 alert=0 badge=0 pending=quiet delivered=", started)
            command("clock", "advance", "30")
            self.assertIn("present quiet", lines("present quiet"))
            command("notification", "tap", "quiet")
            self.assertEqual(lines("tapped")[-1],
                             "tapped async quiet com.apple.UNNotificationDefaultActionIdentifier")

    def test_center_first_used_in_the_background(self):
        with self.session("late") as (command, lines, log):
            lines("launched")
            command("lifecycle", "background")
            lines("scheduled")
            command("clock", "advance", "30")
            self.assertEqual(log.read_text(), "")
            command("lifecycle", "foreground")
            command("notification", "tap", "late")
            self.assertEqual(lines("tapped")[-1], "tapped late com.apple.UNNotificationDefaultActionIdentifier")


if __name__ == "__main__":
    unittest.main()
