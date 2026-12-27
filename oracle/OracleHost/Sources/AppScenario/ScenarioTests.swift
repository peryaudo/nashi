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
        let coordinate: [SnapshotSelector]?
        let point: [Double]?
        let text: String?
        let orientation: String?
        let windowMustFollow: Bool?
        let service: String?
        let answer: String?
        let duration: Double?
        let by: [Int]?
        let reactivate: Bool?
        let wait: Wait
    }
    enum Wait: Decodable {
        case element(Element)
        case snapshot(SnapshotWait)

        private enum CodingKeys: String, CodingKey { case snapshot }
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            if container.contains(.snapshot) {
                self = .snapshot(try container.decode(SnapshotWait.self, forKey: .snapshot))
            } else {
                self = .element(try Element(from: decoder))
            }
        }
    }
    struct Manifest: Decodable {
        let steps: [Step]
        let logPrefix: String?
        let arguments: [String]?
    }

    @MainActor
    private func rotate(_ step: Step, in directory: URL) throws -> Bool {
        let request = directory.appendingPathComponent("rotation-request.txt")
        let size = directory.appendingPathComponent("rotation-size-\(step.id).json")
        try Data(step.id.utf8).write(to: request, options: .atomic)
        func readSize() throws -> (time: Double, dimensions: [Double])? {
            guard FileManager.default.fileExists(atPath: size.path) else { return nil }
            let sample = try JSONDecoder().decode([Double].self, from: Data(contentsOf: size))
            guard sample.count == 3, sample.allSatisfy(\.isFinite), sample[1] > 0, sample[2] > 0 else {
                throw CocoaError(.fileReadCorruptFile)
            }
            return (sample[0], Array(sample.dropFirst()))
        }

        let clock = ProcessInfo.processInfo
        let readyBy = clock.systemUptime + 2
        var before = try readSize()?.dimensions
        while before == nil, clock.systemUptime < readyBy {
            Thread.sleep(forTimeInterval: 0.05)
            before = try readSize()?.dimensions
        }
        let landscape = step.orientation == "landscape"
        // Device left gives interface right (Apple's UIInterfaceOrientation documentation).
        let device = XCUIDevice.shared
        let start = clock.systemUptime
        device.orientation = landscape ? .landscapeLeft : .portrait
        let orientation: String
        switch device.orientation {
        case .portrait: orientation = "portrait"
        case .portraitUpsideDown: orientation = "portraitUpsideDown"
        case .landscapeLeft: orientation = "landscapeLeft"
        case .landscapeRight: orientation = "landscapeRight"
        case .faceUp: orientation = "faceUp"
        case .faceDown: orientation = "faceDown"
        default: orientation = "unknown"
        }

        let deadline = start + 5
        var changed: Double?
        var after: [Double]?
        var followed = false
        repeat {
            if let sample = try readSize(), (start...deadline).contains(sample.time) {
                after = sample.dimensions
                if changed == nil, let before, before != sample.dimensions {
                    changed = sample.time - start
                }
                let width = sample.dimensions[0]
                let height = sample.dimensions[1]
                followed = landscape ? width > height : height > width
                if followed && changed != nil { break }
            }
            if clock.systemUptime >= deadline { break }
            Thread.sleep(forTimeInterval: 0.05)
        } while true

        try FileManager.default.removeItem(at: request)
        let observation: [String: Any] = [
            "deviceOrientation": orientation,
            "windowBefore": before.map { $0 as Any } ?? NSNull(),
            "windowAfter": after.map { $0 as Any } ?? NSNull(),
            "changedAfterSeconds": changed.map { $0 as Any } ?? NSNull()
        ]
        try JSONSerialization.data(withJSONObject: observation).write(
            to: directory.appendingPathComponent("rotation-\(step.id).json"), options: .atomic)
        if step.windowMustFollow == true && !followed {
            try Data(step.id.utf8).write(to: directory.appendingPathComponent("window-did-not-turn.txt"),
                                         options: .atomic)
            XCTFail("\(step.id): The simulator's window did not turn")
            return false
        }
        return true
    }

    @MainActor
    private func element(_ spec: Element, in app: XCUIApplication) -> XCUIElement {
        let queries: [String: XCUIElementQuery] = [
            "staticText": app.staticTexts, "button": app.buttons,
            "searchField": app.searchFields, "textField": app.textFields, "image": app.images,
            "any": app.descendants(matching: .any)
        ]
        let query = queries[spec.type]!
        if let prefix = spec.labelPrefix {
            return query.matching(NSPredicate(format: "label BEGINSWITH %@", prefix)).firstMatch
        }
        return spec.label.map { query.matching(identifier: $0).firstMatch } ?? query.firstMatch
    }

    @MainActor
    private func typeAtCoordinate(_ text: String, in app: XCUIApplication) {
        // The oracle search tap opened the keyboard, but the application's
        // accessibility hierarchy contained only the environment controls.
        // Enter letters using the visible keyboard when the field is inaccessible.
        let keyboard = app.keyboards.firstMatch
        let supported = text.unicodeScalars.allSatisfy {
            (65...90).contains($0.value) || (97...122).contains($0.value) || $0.value == 32
        }
        guard supported, keyboard.waitForExistence(timeout: 5) else {
            app.typeText(text)
            return
        }
        for character in text {
            let label = String(character)
            let key = keyboard.keys.matching(NSPredicate(format: "label == %@", label)).firstMatch
            if !key.exists && character.isLetter {
                let shift = keyboard.buttons.matching(identifier: "shift").firstMatch
                guard shift.exists && shift.isHittable else {
                    XCTFail("Keyboard shift unavailable while typing \(label)")
                    return
                }
                shift.tap()
            }
            guard key.waitForExistence(timeout: 5), key.isHittable else {
                XCTFail("Keyboard key unavailable while typing \(label)")
                return
            }
            key.tap()
        }
    }

    @MainActor
    func testScenario() throws {
        continueAfterFailure = false
        let directory = URL(fileURLWithPath: try XCTUnwrap(ProcessInfo.processInfo.environment["NASHI_SCENARIO_EXCHANGE"]))
        let manifest = try JSONDecoder().decode(Manifest.self,
            from: Data(contentsOf: directory.appendingPathComponent("scenario.json")))
        let app = XCUIApplication()
        app.launchEnvironment["NASHI_SCENARIO_EXCHANGE"] = directory.path
        if manifest.logPrefix != nil { app.launchEnvironment["NASHI_SCENARIO_LOGS"] = "1" }
        let locale = try XCTUnwrap(ProcessInfo.processInfo.environment["NASHI_SCENARIO_LOCALE"])
        let language = locale.split(whereSeparator: { $0 == "_" || $0 == "-" }).first ?? "en"
        app.launchEnvironment["TZ"] = try XCTUnwrap(ProcessInfo.processInfo.environment["NASHI_SCENARIO_TZ"])
        app.launchArguments = ["-AppleLocale", locale, "-AppleLanguages", "(\(language))"]
            + (manifest.arguments ?? [])
        // The device keeps its orientation between runs.
        XCUIDevice.shared.orientation = .portrait
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        let actionDiagnostic = directory.appendingPathComponent("action-point.txt")
        var serial = 0
        var previous: SnapshotNode.Structure?
        for (index, step) in manifest.steps.enumerated() {
            func captureState() throws {
                try Data("\(step.id): \(app.state) (\(app.state.rawValue))\n".utf8).write(
                    to: directory.appendingPathComponent("app-state.txt"), options: .atomic)
            }
            func requestSnapshot(timeout: TimeInterval) throws -> SnapshotNode? {
                try Data().write(to: directory.appendingPathComponent("sample-request-\(serial)"), options: .atomic)
                let tree = directory.appendingPathComponent("sample-tree-\(serial).json")
                let scene = directory.appendingPathComponent("sample-scene-\(serial).txt")
                let deadline = Date().addingTimeInterval(timeout)
                while !FileManager.default.fileExists(atPath: tree.path), Date() < deadline,
                      app.state != .notRunning {
                    Thread.sleep(forTimeInterval: 0.05)
                }
                let hasTree = FileManager.default.fileExists(atPath: tree.path)
                if hasTree || FileManager.default.fileExists(atPath: scene.path) {
                    try Data(contentsOf: scene).write(to: directory.appendingPathComponent("scene-state-\(index).txt"), options: .atomic)
                }
                guard hasTree else { return nil }
                let data = try Data(contentsOf: tree)
                let decoder = JSONDecoder()
                decoder.nonConformingFloatDecodingStrategy = .convertFromString(
                    positiveInfinity: "+Infinity", negativeInfinity: "-Infinity", nan: "NaN")
                let snapshot = try decoder.decode(SnapshotDocument.self, from: data).tree()
                if manifest.logPrefix != nil {
                    try Data(contentsOf: directory.appendingPathComponent("sample-log-\(serial).txt")).write(
                        to: directory.appendingPathComponent("log-\(index).txt"), options: .atomic)
                }
                try data.write(to: directory.appendingPathComponent("tree-\(index).json"), options: .atomic)
                serial += 1
                return snapshot
            }
            func failedWait(_ reason: String) throws {
                try Data(String(index).utf8).write(
                    to: directory.appendingPathComponent("failed-wait.txt"), options: .atomic)
                try captureState()
                _ = try requestSnapshot(timeout: 5)
                try captureState()
                XCTFail("\(step.id): \(reason)\n\(app.debugDescription)")
            }
            func coordinateTarget(_ selectors: [SnapshotSelector]) throws -> (CGPoint, SnapshotNode)? {
                let deadline = Date().addingTimeInterval(20)
                while Date() < deadline, app.state == .runningForeground {
                    guard let snapshot = try requestSnapshot(timeout: max(0, deadline.timeIntervalSinceNow)) else { break }
                    if let point = snapshot.coordinate(matching: selectors) { return (point, snapshot) }
                    Thread.sleep(forTimeInterval: 0.5)
                }
                return nil
            }
            func tap(_ coordinate: XCUICoordinate, snapshot: SnapshotNode?) throws {
                let point = coordinate.screenPoint
                let frame = app.frame
                var lines = ["Step \(step.id): \(step.action) at screen point \(point)",
                             "Application frame: \(frame)",
                             "In-process views under the point:"]
                if let snapshot, frame.width > 0, frame.height > 0, !snapshot.rect.isNull {
                    let window = snapshot.rect
                    let rootPoint = CGPoint(x: window.minX + point.x - frame.minX,
                                            y: window.minY + point.y - frame.minY)
                    lines.append("Root point: \(rootPoint)")
                    let views = snapshot.views(at: rootPoint)
                    lines.append(contentsOf: views.isEmpty ? ["(no views)"] : views)
                } else {
                    lines.append("(no window snapshot or application frame)")
                }
                try Data((lines.joined(separator: "\n") + "\n").utf8).write(to: actionDiagnostic, options: .atomic)
                if let by = step.by {
                    let end = coordinate.withOffset(CGVector(dx: by[0], dy: by[1]))
                    guard app.frame.contains(end.screenPoint) else {
                        try failedWait("The swipe leaves the window")
                        return
                    }
                    // 200 points a second at the pinned device's 3 pixels a point
                    // (https://developer.apple.com/documentation/xcuiautomation/xcuigesturevelocity). The rest
                    // before the lift leaves no content running on.
                    coordinate.press(forDuration: 0, thenDragTo: end, withVelocity: XCUIGestureVelocity(rawValue: 600),
                                     thenHoldForDuration: 0.5)
                } else if let duration = step.duration {
                    coordinate.press(forDuration: duration)
                } else {
                    coordinate.tap()
                }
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
            case "relaunch":
                guard app.state == .runningForeground else {
                    XCTFail("\(step.id): app is no longer foreground before the relaunch")
                    return
                }
                // The same application object keeps the arguments and the environment, and `launch()`
                // installs nothing (https://developer.apple.com/documentation/xcuiautomation/xcuiapplication).
                app.terminate()
                guard app.wait(for: .notRunning, timeout: 10) else {
                    try captureState()
                    XCTFail("\(step.id): app did not end")
                    return
                }
                // A request that no tree answered would be answered by the new process before it is asked.
                for name in ["sample-request-\(serial)", "sample-scene-\(serial).txt"] {
                    let file = directory.appendingPathComponent(name)
                    if FileManager.default.fileExists(atPath: file.path) {
                        try FileManager.default.removeItem(at: file)
                    }
                }
                try setAsideServedFixtures(in: directory)
                app.launch()
            case "tap", "press", "swipe", "type":
                let target = step.element.map { element($0, in: app) }
                if let target, target.waitForExistence(timeout: step.coordinate == nil && step.point == nil ? 20 : 2), target.isHittable {
                    let snapshot = try requestSnapshot(timeout: 5)
                    try tap(target.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)), snapshot: snapshot)
                    if step.action == "type" {
                        target.typeText(try XCTUnwrap(step.text))
                    }
                } else if let point = step.point {
                    let snapshot = try requestSnapshot(timeout: 5)
                    try tap(app.coordinate(withNormalizedOffset: CGVector(dx: point[0], dy: point[1])), snapshot: snapshot)
                    if step.action == "type" {
                        typeAtCoordinate(try XCTUnwrap(step.text), in: app)
                    }
                } else if let selectors = step.coordinate,
                          let (point, snapshot) = try coordinateTarget(selectors) {
                    try tap(app.coordinate(withNormalizedOffset: CGVector(dx: point.x, dy: point.y)), snapshot: snapshot)
                    if step.action == "type" {
                        typeAtCoordinate(try XCTUnwrap(step.text), in: app)
                    }
                } else {
                    try failedWait("No hittable element or matching snapshot coordinate")
                    return
                }
            case "rotate":
                guard try rotate(step, in: directory) else { return }
            case "permission":
                let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
                // Permission alerts belong to SpringBoard, not to the app
                // (https://developer.apple.com/forums/thread/15971), and are in the device's
                // language. The oracle shows the refusing button first of the two.
                let buttons = springboard.alerts.firstMatch.buttons
                let answer = try XCTUnwrap(step.answer)
                let button = buttons.element(boundBy: answer == "grant" ? 1 : 0)
                guard button.waitForExistence(timeout: 20), buttons.count == 2 else {
                    try Data(springboard.debugDescription.utf8).write(
                        to: directory.appendingPathComponent("springboard.txt"), options: .atomic)
                    try failedWait("No permission alert of two buttons to answer")
                    return
                }
                button.tap()
                // One tap only: a second would answer whatever stands there now.
                let gone = Date().addingTimeInterval(10)
                while springboard.alerts.firstMatch.exists, Date() < gone {
                    Thread.sleep(forTimeInterval: 0.05)
                }
                guard !springboard.alerts.firstMatch.exists else {
                    try Data(springboard.debugDescription.utf8).write(
                        to: directory.appendingPathComponent("springboard.txt"), options: .atomic)
                    try failedWait("The permission alert is still there after its button was tapped")
                    return
                }
            default:
                XCTFail("Unknown action \(step.action)")
                return
            }
            try captureState()
            // Whether a launching step's wait holds at the first reading after launch() returned.
            func recordFirstReading(_ held: Bool) throws {
                guard step.action == "launch" || step.action == "relaunch" else { return }
                try Data(String(held).utf8).write(
                    to: directory.appendingPathComponent("first-reading-\(index).txt"), options: .atomic)
            }
            var captured: SnapshotNode?
            switch step.wait {
            case .element(let spec):
                try recordFirstReading(element(spec, in: app).exists)
                if element(spec, in: app).waitForExistence(timeout: 20) {
                    Thread.sleep(forTimeInterval: 1)
                    captured = try requestSnapshot(timeout: 20)
                }
            case .snapshot(let spec):
                let deadline = Date().addingTimeInterval(30)
                var stability = SnapshotStability()
                var first = true
                while Date() < deadline, app.state == .runningForeground {
                    let served = spec.fixtures.allSatisfy {
                        FileManager.default.fileExists(atPath: directory.appendingPathComponent("served-\($0)").path)
                    }
                    guard let snapshot = try requestSnapshot(timeout: max(0, deadline.timeIntervalSinceNow)) else { break }
                    let matched = spec.match.map { snapshot.coordinate(matching: $0) != nil } ?? true
                    if first {
                        first = false
                        try recordFirstReading(served && matched && !snapshot.rect.isNull)
                    }
                    if stability.observe(snapshot, ready: served && matched, changedFrom: spec.changed ? previous : nil) {
                        captured = snapshot
                        break
                    }
                    Thread.sleep(forTimeInterval: 0.5)
                }
            }
            try captureState()
            guard let captured else {
                // The snapshot wait itself can fail if there is no key window.
                // Retry in diagnostic mode, which also accepts other scene windows.
                try failedWait("Step wait expired before an accepted snapshot")
                return
            }
            guard app.state == .runningForeground else {
                XCTFail("\(step.id): app is no longer foreground")
                return
            }
            if FileManager.default.fileExists(atPath: directory.appendingPathComponent("screenshots").path) {
                try Data().write(to: directory.appendingPathComponent("shot-request-\(index)"), options: .atomic)
                let shot = directory.appendingPathComponent("shot-\(index).png")
                let failure = directory.appendingPathComponent("shot-error.txt")
                let deadline = Date().addingTimeInterval(70)
                while !FileManager.default.fileExists(atPath: shot.path) {
                    guard Date() < deadline, !FileManager.default.fileExists(atPath: failure.path) else {
                        let reason = (try? String(contentsOf: failure, encoding: .utf8)) ?? "no answer"
                        XCTFail("\(step.id): no screenshot: \(reason)")
                        return
                    }
                    Thread.sleep(forTimeInterval: 0.05)
                }
            }
            previous = captured.structure
            if FileManager.default.fileExists(atPath: actionDiagnostic.path) {
                try FileManager.default.removeItem(at: actionDiagnostic)
            }
        }
        app.terminate()
    }
}
