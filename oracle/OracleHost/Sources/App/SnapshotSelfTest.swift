// SPDX-License-Identifier: Apache-2.0

import ProbeKit
import UIKit

private final class SnapshotContainer: UIView {}

/// Exercises the public recorder API with real UIKit before running the oracle's probes.
@MainActor
func checkUIKitSnapshot() throws {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
    let container = SnapshotContainer(frame: CGRect(x: 10, y: 20, width: 40, height: 30))
    let inner = UIView(frame: CGRect(x: 3, y: 4, width: 12, height: 8))
    let sibling = UIView(frame: CGRect(x: 60, y: 5, width: 20, height: 10))
    root.addSubview(container)
    container.addSubview(inner)
    root.addSubview(sibling)

    let blue = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
    let red = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    for view in [root, container, inner, sibling] {
        view.tintColor = blue
        view.isAccessibilityElement = false
        view.accessibilityElements = nil
    }
    inner.backgroundColor = red
    inner.alpha = 0.5
    inner.layer.cornerRadius = 2
    sibling.isHidden = true

    // The fixture's documented class is UIView; the host's API inventory grows separately.
    let recorder = Recorder(probeID: "OracleHost/SelfTest/snapshot", publicClassNames: ["UIView"])
    recorder.snapshot("tree", root, size: CGSize(width: 100, height: 80))

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    root.frame.origin = CGPoint(x: 5, y: 7)
    window.addSubview(root)
    withExtendedLifetime(window) {
        recorder.snapshot("windowTree", root, size: CGSize(width: 100, height: 80))
    }

    func numbers(_ values: [Double]) -> JSONValue {
        .array(values.map { .number($0) })
    }

    func node(_ name: String, frame: [Double], rootFrame: [Double], hidden: Bool = false,
              alpha: Double = 1, background: JSONValue = .null, radius: Double = 0,
              children: [JSONValue] = []) -> JSONValue {
        let bounds = numbers([0, 0, frame[2], frame[3]])
        return .object([
            "class": .string(name),
            "frame": numbers(frame),
            "bounds": bounds,
            "rootFrame": numbers(rootFrame),
            "isHidden": .bool(hidden),
            "alpha": .number(alpha),
            "backgroundColor": background,
            "tintColor": numbers([0, 0, 1, 1]),
            "layer": .object([
                "position": numbers([frame[0] + frame[2] / 2, frame[1] + frame[3] / 2]),
                "bounds": bounds,
                "transform": numbers([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]),
                "cornerRadius": .number(radius),
                "opacity": .number(alpha),
            ]),
            "children": .array(children),
        ])
    }

    let expectedTree = node("UIView", frame: [0, 0, 100, 80], rootFrame: [0, 0, 100, 80], children: [
        node("<private>", frame: [10, 20, 40, 30], rootFrame: [10, 20, 40, 30], children: [
            node("UIView", frame: [3, 4, 12, 8], rootFrame: [13, 24, 12, 8],
                 alpha: 0.5, background: numbers([1, 0, 0, 1]), radius: 2),
        ]),
        node("UIView", frame: [60, 5, 20, 10], rootFrame: [60, 5, 20, 10], hidden: true),
    ])
    let windowTree = node("UIView", frame: [5, 7, 100, 80], rootFrame: [5, 7, 100, 80], children: [
        node("<private>", frame: [10, 20, 40, 30], rootFrame: [15, 27, 40, 30], children: [
            node("UIView", frame: [3, 4, 12, 8], rootFrame: [18, 31, 12, 8],
                 alpha: 0.5, background: numbers([1, 0, 0, 1]), radius: 2),
        ]),
        node("UIView", frame: [60, 5, 20, 10], rootFrame: [65, 12, 20, 10], hidden: true),
    ])
    let expected: JSONValue = .object([
        "probe": .string("OracleHost/SelfTest/snapshot"),
        "schema": .integer(1),
        "screenshots": .array([]),
        "records": .array([
            .object(["key": .string("tree"), "kind": .string("snapshot"), "value": expectedTree]),
            .object(["key": .string("windowTree"), "kind": .string("snapshot"), "value": windowTree]),
        ]),
    ])
    guard recorder.resultJSON() == expected.serialized(pretty: true) + "\n" else {
        throw HostError("UIKit snapshot self-test differs from the schema:\nexpected:\n\(expected.serialized(pretty: true))\nactual:\n\(recorder.resultJSON())")
    }
}
