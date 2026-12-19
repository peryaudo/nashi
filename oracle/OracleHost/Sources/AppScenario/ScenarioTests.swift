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
        continueAfterFailure = false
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
            switch step.action {
            case "launch":
                app.launch()
            case "tap", "type":
                let target = element(try XCTUnwrap(step.element), in: app)
                XCTAssertTrue(target.waitForExistence(timeout: 20), "\(step.id): \(app.debugDescription)")
                target.tap()
                if step.action == "type" {
                    target.typeText(try XCTUnwrap(step.text))
                }
            default:
                XCTFail("Unknown action \(step.action)")
            }
            XCTAssertTrue(element(step.wait, in: app).waitForExistence(timeout: 20),
                          "\(step.id): \(app.debugDescription)")
            // Let UI animations settle before requesting the in-process UIKit snapshot.
            Thread.sleep(forTimeInterval: 1)
            try Data().write(to: directory.appendingPathComponent("request-\(index)"), options: .atomic)
            let tree = directory.appendingPathComponent("tree-\(index).json")
            let deadline = Date().addingTimeInterval(20)
            while !FileManager.default.fileExists(atPath: tree.path), Date() < deadline {
                Thread.sleep(forTimeInterval: 0.05)
            }
            XCTAssertTrue(FileManager.default.fileExists(atPath: tree.path), step.id)
            XCTAssertEqual(app.state, .runningForeground, step.id)
        }
        app.terminate()
    }
}
