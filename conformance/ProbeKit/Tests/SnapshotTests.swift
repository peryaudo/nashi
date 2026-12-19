// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest
@testable import ProbeKit

final class SnapshotTests: XCTestCase {
    private func node(_ className: String, text: SnapshotText? = nil, children: [SnapshotNode] = []) -> SnapshotNode {
        SnapshotNode(
            className: className,
            frame: [10, 20, 100, 50.3333333],
            bounds: [0, 0, 100, 50.3333333],
            rootFrame: [15, 25, 100, 50.3333333],
            isHidden: false,
            alpha: 0.5,
            backgroundColor: .rgba([1, 0, 0.5019607843, 1]),
            tintColor: .absent,
            text: text,
            layer: SnapshotLayer(
                position: [60, 45.16666665], bounds: [0, 0, 100, 50.3333333],
                transform: [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1], cornerRadius: 4, opacity: 0.5),
            accessibility: nil,
            accessibilityElements: nil,
            children: children)
    }

    func testNodeDocument() throws {
        let r = Recorder(probeID: "UIKit/UILabel/basic", publicClassNames: ["UILabel"])
        try r.recordSnapshot("tree", root: node("UILabel", text: SnapshotText(string: "Hi", pointSize: 17)))
        let expected = """
            {
              "probe": "UIKit/UILabel/basic",
              "records": [
                {
                  "key": "tree",
                  "kind": "snapshot",
                  "value": {
                    "alpha": 0.5,
                    "backgroundColor": [1.0, 0.0, 0.501961, 1.0],
                    "bounds": [0.0, 0.0, 100.0, 50.333333],
                    "children": [],
                    "class": "UILabel",
                    "frame": [10.0, 20.0, 100.0, 50.333333],
                    "isHidden": false,
                    "layer": {
                      "bounds": [0.0, 0.0, 100.0, 50.333333],
                      "cornerRadius": 4.0,
                      "opacity": 0.5,
                      "position": [60.0, 45.166667],
                      "transform": [1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0]
                    },
                    "rootFrame": [15.0, 25.0, 100.0, 50.333333],
                    "text": {
                      "pointSize": 17.0,
                      "string": "Hi"
                    },
                    "tintColor": null
                  }
                }
              ],
              "schema": 1,
              "screenshots": []
            }

            """
        XCTAssertEqual(r.resultJSON(), expected)
    }

    private func members(_ value: JSONValue?) -> [String: JSONValue] {
        if case .object(let members)? = value { return members }
        XCTFail("not an object: \(String(describing: value))")
        return [:]
    }

    private func children(_ value: JSONValue?) -> [JSONValue] {
        if case .array(let elements)? = members(value)["children"] { return elements }
        XCTFail("no children: \(String(describing: value))")
        return []
    }

    func testUndocumentedClassesAreHiddenAndTheirChildrenKept() {
        let label = node("UILabel", text: SnapshotText(string: "inner", pointSize: 12))
        let hidden = node("_UISecretLabel", text: SnapshotText(string: "secret text", pointSize: 13), children: [label])
        let root = node("UIView", children: [hidden, node("MyProbeView")])
        let value = root.json(publicClassNames: ["UIView", "UILabel"])

        XCTAssertEqual(members(value)["class"], .string("UIView"))
        XCTAssertNil(members(value)["text"])
        let rootChildren = children(value)
        XCTAssertEqual(rootChildren.count, 2)
        let privateNode = members(rootChildren.first)
        XCTAssertEqual(privateNode["class"], .string("<private>"))
        XCTAssertNil(privateNode["text"])
        XCTAssertEqual(privateNode["frame"], .array([.number(10), .number(20), .number(100), .number(50.3333333)]))
        XCTAssertEqual(members(rootChildren.last)["class"], .string("<private>"))
        let inner = members(children(rootChildren.first).first)
        XCTAssertEqual(inner["class"], .string("UILabel"))
        XCTAssertEqual(inner["text"], .object(["string": .string("inner"), "pointSize": .number(12)]))
        XCTAssertEqual(inner["rootFrame"], .array([.number(15), .number(25), .number(100), .number(50.3333333)]))

        let text = value.serialized()
        XCTAssertFalse(text.contains("_UISecretLabel"))
        XCTAssertFalse(text.contains("MyProbeView"))
        XCTAssertFalse(text.contains("secret text"))
    }

    /// With no list of documented classes every node would be "<private>", which is never
    /// compared: the snapshot would pass whatever the views were.
    func testASnapshotWithoutAListOfDocumentedClassesIsRejected() throws {
        let r = Recorder(probeID: "M/A/p")
        assertFails("snapshot(\"tree\"): the recorder was given no public class names") {
            try r.recordSnapshot("tree", root: node("UIView"))
        }
        assertFails("recorded nothing") { _ = try r.document() }
    }

    func testSnapshotKeysMustBeNonEmptyAndUnique() throws {
        let r = Recorder(probeID: "M/A/p", publicClassNames: ["UIView"])
        try r.recordSnapshot("tree", root: node("UIView"))
        assertFails("the key \"tree\" was recorded twice") { try r.recordSnapshot("tree", root: node("UIView")) }
        assertFails("a key must not be empty") { try r.recordSnapshot("", root: node("UIView")) }
    }

    func testTheSnapshotSizeMustBeFiniteAndNotNegative() {
        XCTAssertNoThrow(try Recorder.check(snapshotSize: 0, 0, key: "k"))
        XCTAssertNoThrow(try Recorder.check(snapshotSize: 390, 844.5, key: "k"))
        XCTAssertNoThrow(try Recorder.check(snapshotSize: 10_000, 10_000, key: "k"))
        let bad: [(Double, Double)] = [
            (.nan, 1), (1, .nan), (.infinity, 1), (1, .infinity), (-.infinity, 1), (-1, 1), (1, -0.001),
            (10_000.001, 1), (1, 10_000.001), (1e300, 1), (1, .greatestFiniteMagnitude),
        ]
        for (width, height) in bad {
            assertFails("snapshot(\"k\"): each side of the size must be 0...10000.0 points, not \(width) x \(height)") {
                try Recorder.check(snapshotSize: width, height, key: "k")
            }
        }
    }

    func testSampleBitmapRoundsUpAndSelectsContainingPixel() throws {
        let bitmap = try SampleBitmap(width: 3.25, height: 2.5, key: "k")
        XCTAssertEqual(bitmap.width, 4)
        XCTAssertEqual(bitmap.height, 3)
        let first = try bitmap.pixel(x: 0, y: 0, key: "k")
        XCTAssertEqual(first.column, 0)
        XCTAssertEqual(first.row, 0)
        let last = try bitmap.pixel(x: 3.24, y: 2.49, key: "k")
        XCTAssertEqual(last.column, 3)
        XCTAssertEqual(last.row, 2)
        let largest = try SampleBitmap(width: 2048, height: 2048, key: "k")
        XCTAssertEqual(largest.width, 2048)
        XCTAssertEqual(largest.height, 2048)
    }

    func testSampleBitmapRejectsInvalidSizesAndPoints() throws {
        for invalid in [Double.nan, .infinity, -.infinity, -1, 0, 2048.001, .greatestFiniteMagnitude] {
            for (width, height) in [(invalid, 1.0), (1.0, invalid)] {
                assertFails("samples(\"k\"): each side must be above 0 and at most 2048.0 points") {
                    _ = try SampleBitmap(width: width, height: height, key: "k")
                }
            }
        }
        let bitmap = try SampleBitmap(width: 3.25, height: 3.25, key: "k")
        for invalid in [Double.nan, .infinity, -.infinity, -0.01, 3.25, 4, .greatestFiniteMagnitude] {
            for (x, y) in [(invalid, 1.0), (1.0, invalid)] {
                assertFails("samples(\"k\"): point (\(x), \(y)) is outside the bitmap") {
                    _ = try bitmap.pixel(x: x, y: y, key: "k")
                }
            }
        }
    }

    /// A screenshot allocates a bitmap as large as the view, so the bounds have an upper limit too.
    func testTheBoundsOfAScreenshotMustBeFiniteWithAnAreaAndNotHuge() {
        XCTAssertNoThrow(try Recorder.check(screenshotBounds: [0, 0, 1, 1], key: "k"))
        XCTAssertNoThrow(try Recorder.check(screenshotBounds: [-5, 12.5, 390, 844], key: "k"))
        XCTAssertNoThrow(try Recorder.check(screenshotBounds: [0, 0, 2_048, 2_048], key: "k"))
        let bad: [[Double]] = [
            [0, 0, 0, 1], [0, 0, 1, 0], [0, 0, -1, 1], [0, 0, 1, -1],
            [0, 0, .nan, 1], [0, 0, 1, .nan], [.nan, 0, 1, 1], [0, .nan, 1, 1],
            [0, 0, .infinity, 1], [0, 0, 1, .infinity], [.infinity, 0, 1, 1], [0, -.infinity, 1, 1],
            [0, 0, 2_048.5, 1], [0, 0, 1, 2_049], [0, 0, 1e300, 1e300],
            [], [0, 0, 1], [0, 0, 1, 1, 1],
        ]
        for bounds in bad {
            assertFails("screenshot(\"k\"): the view's bounds must be finite with a width and a height above 0 and at most 2048.0 points") {
                try Recorder.check(screenshotBounds: bounds, key: "k")
            }
        }
    }

    /// No color, a color with components, and a color without components are three different records.
    func testColors() {
        var view = node("UIView")
        view.backgroundColor = .absent
        view.tintColor = .unconvertible
        let value = members(view.json(publicClassNames: ["UIView"]))
        XCTAssertEqual(value["backgroundColor"], .null)
        XCTAssertEqual(value["tintColor"], .string("<unconvertible>"))
        view.tintColor = .rgba([0, 0.25, 1, 0.5])
        XCTAssertEqual(members(view.json(publicClassNames: ["UIView"]))["tintColor"], .array([.number(0), .number(0.25), .number(1), .number(0.5)]))
    }

    /// A number that is not finite is written as the string of the comparator's contract, also
    /// under a member that is compared with a tolerance: the string then matches exactly or not.
    func testNonFiniteNumbersInANode() throws {
        var view = node("UIView")
        view.frame = [.infinity, -.infinity, 0, 0]
        view.alpha = .nan
        let r = Recorder(probeID: "M/A/p", publicClassNames: ["UIView"])
        try r.recordSnapshot("tree", root: view)
        let text = r.resultJSON()
        XCTAssertTrue(text.contains("\"frame\": [\"+Infinity\", \"-Infinity\", 0.0, 0.0],\n"), text)
        XCTAssertTrue(text.contains("\"alpha\": \"NaN\",\n"), text)
        XCTAssertNotNil(try JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any])
    }

    func testWithoutAListOfDocumentedClassesEveryClassOfANodeIsHidden() {
        let value = node("UIView", children: [node("UILabel", text: SnapshotText(string: "t", pointSize: 1))]).json(publicClassNames: [])
        let text = value.serialized(pretty: true)
        XCTAssertFalse(text.contains("UIView"))
        XCTAssertFalse(text.contains("UILabel"))
        XCTAssertTrue(text.contains("\"class\": \"<private>\""))
        XCTAssertFalse(text.contains("\"text\""))
    }

    func testTextWithoutAStringOrFont() {
        let value = node("UITextField", text: SnapshotText(string: nil, pointSize: nil)).json(publicClassNames: ["UITextField"])
        XCTAssertEqual(members(value)["text"], .object(["string": .null, "pointSize": .null]))
    }

    func testAccessibility() {
        var element = node("UIButton")
        XCTAssertNil(members(element.json(publicClassNames: ["UIButton"]))["accessibility"])
        XCTAssertNil(members(element.json(publicClassNames: ["UIButton"]))["accessibilityElements"])
        element.accessibility = SnapshotAccessibility(label: "OK", value: nil, traits: 1, frame: [0, 59, 44, 44])
        element.accessibilityElements = [SnapshotAccessibility(label: nil, value: "50%", traits: UInt64.max, frame: [1, 2, 3, 4])]
        let value = members(element.json(publicClassNames: ["UIButton"]))
        XCTAssertEqual(value["accessibility"], .object([
            "label": .string("OK"), "value": .null, "traits": .integer(1),
            "frame": .array([.number(0), .number(59), .number(44), .number(44)]),
        ]))
        XCTAssertEqual(value["accessibilityElements"], .array([.object([
            "label": .null, "value": .string("50%"), "traits": .unsignedInteger(.max),
            "frame": .array([.number(1), .number(2), .number(3), .number(4)]),
        ])]))
        // Accessibility is observed through public API on any view, so it stays on a hidden class.
        XCTAssertNotNil(members(element.json(publicClassNames: []))["accessibility"])
        XCTAssertNotNil(members(element.json(publicClassNames: ["UIView"]))["accessibility"])
        // A view that lists no elements differs from one that lists none of its own.
        element.accessibilityElements = []
        XCTAssertEqual(members(element.json(publicClassNames: ["UIButton"]))["accessibilityElements"], .array([]))
    }
}
