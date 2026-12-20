// SPDX-License-Identifier: Apache-2.0
import XCTest

final class ScenarioTests: XCTestCase {
    struct Element: Decodable {
        let type: String
        let label: String?
        let labelPrefix: String?
    }
    struct Step: Decodable {
        let id: String
        let action: String
        let element: Element?
        let text: String?
        let reactivate: Bool?
        let wait: Element
    }
    struct Manifest: Decodable {
        let steps: [Step]
    }

    @MainActor
    private func element(_ spec: Element, in app: XCUIApplication) -> XCUIElement {
        let queries: [String: XCUIElementQuery] = [
            "staticText": app.staticTexts, "button": app.buttons,
            "searchField": app.searchFields, "image": app.images,
            "any": app.descendants(matching: .any)
        ]
        let query = queries[spec.type]!
        if let prefix = spec.labelPrefix {
            return query.matching(NSPredicate(format: "label BEGINSWITH %@", prefix)).firstMatch
        }
        return spec.label.map { query.matching(identifier: $0).firstMatch } ?? query.firstMatch
    }

    @MainActor
    func testScenario() throws {
        continueAfterFailure = true
        let directory = URL(fileURLWithPath: try XCTUnwrap(ProcessInfo.processInfo.environment["NASHI_SCENARIO_EXCHANGE"]))
        let manifest = try JSONDecoder().decode(Manifest.self,
            from: Data(contentsOf: directory.appendingPathComponent("scenario.json")))
        let app = XCUIApplication()
        app.launchEnvironment["NASHI_SCENARIO_EXCHANGE"] = directory.path
        let locale = try XCTUnwrap(ProcessInfo.processInfo.environment["NASHI_SCENARIO_LOCALE"])
        let language = locale.split(whereSeparator: { $0 == "_" || $0 == "-" }).first ?? "en"
        app.launchEnvironment["TZ"] = try XCTUnwrap(ProcessInfo.processInfo.environment["NASHI_SCENARIO_TZ"])
        app.launchArguments = ["-AppleLocale", locale, "-AppleLanguages", "(\(language))"]
        for (index, step) in manifest.steps.enumerated() {
            func captureState() throws {
                try Data("\(step.id): \(app.state) (\(app.state.rawValue))\n".utf8).write(
                    to: directory.appendingPathComponent("app-state.txt"), options: .atomic)
            }
            func requestSnapshot(timeout: TimeInterval) throws -> Bool {
                try Data().write(to: directory.appendingPathComponent("request-\(index)"), options: .atomic)
                let tree = directory.appendingPathComponent("tree-\(index).json")
                let deadline = Date().addingTimeInterval(timeout)
                while !FileManager.default.fileExists(atPath: tree.path), Date() < deadline,
                      app.state != .notRunning {
                    Thread.sleep(forTimeInterval: 0.05)
                }
                return FileManager.default.fileExists(atPath: tree.path)
            }
            func failedWait() throws {
                try Data(String(index).utf8).write(
                    to: directory.appendingPathComponent("failed-wait.txt"), options: .atomic)
                try captureState()
                _ = try requestSnapshot(timeout: 5)
                try captureState()
                XCTFail("\(step.id): \(app.debugDescription)")
            }
            try captureState()
            switch step.action {
            case "launch":
                app.launch()
                if step.reactivate == true {
                    guard app.state == .runningForeground else {
                        try captureState()
                        XCTFail("\(step.id): app did not launch into the foreground")
                        return
                    }
                    XCUIDevice.shared.press(.home)
                    let deadline = Date().addingTimeInterval(10)
                    var state = app.state
                    while state == .runningForeground, Date() < deadline {
                        Thread.sleep(forTimeInterval: 0.05)
                        state = app.state
                    }
                    guard state == .runningBackground || state == .runningBackgroundSuspended else {
                        try captureState()
                        XCTFail("\(step.id): app did not enter the background")
                        return
                    }
                    app.activate()
                    guard app.state == .runningForeground else {
                        try captureState()
                        XCTFail("\(step.id): app did not return to the foreground")
                        return
                    }
                }
            case "tap", "type":
                let target = element(try XCTUnwrap(step.element), in: app)
                guard target.waitForExistence(timeout: 20) else {
                    try failedWait()
                    return
                }
                target.tap()
                if step.action == "type" {
                    target.typeText(try XCTUnwrap(step.text))
                }
            default:
                XCTFail("Unknown action \(step.action)")
                return
            }
            try captureState()
            guard element(step.wait, in: app).waitForExistence(timeout: 20) else {
                try failedWait()
                return
            }
            // Let UI animations settle before requesting the in-process UIKit snapshot.
            Thread.sleep(forTimeInterval: 1)
            let captured = try requestSnapshot(timeout: 20)
            try captureState()
            guard captured else {
                // The snapshot wait itself can fail if there is no key window.
                // Retry in diagnostic mode, which also accepts other scene windows.
                try failedWait()
                return
            }
            guard app.state == .runningForeground else {
                XCTFail("\(step.id): app is no longer foreground")
                return
            }
        }
        app.terminate()
    }
}
