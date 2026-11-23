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
            backgroundColor: [1, 0, 0.5019607843, 1],
            tintColor: nil,
            text: text,
            layer: SnapshotLayer(
                position: [60, 45.16666665], bounds: [0, 0, 100, 50.3333333],
                transform: [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1], cornerRadius: 4, opacity: 0.5),
            accessibility: nil,
            accessibilityElements: nil,
            children: children)
    }

    func testNodeDocument() {
        let r = Recorder(probeID: "UIKit/UILabel/basic", publicClassNames: ["UILabel"])
        r.recordSnapshot("tree", root: node("UILabel", text: SnapshotText(string: "Hi", pointSize: 17)))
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

        let text = value.serialized()
        XCTAssertFalse(text.contains("_UISecretLabel"))
        XCTAssertFalse(text.contains("MyProbeView"))
        XCTAssertFalse(text.contains("secret text"))
    }

    func testWithoutAListOfDocumentedClassesEveryClassIsHidden() {
        let r = Recorder(probeID: "p")
        r.recordSnapshot("tree", root: node("UIView", children: [node("UILabel", text: SnapshotText(string: "t", pointSize: 1))]))
        XCTAssertFalse(r.resultJSON().contains("UIView"))
        XCTAssertFalse(r.resultJSON().contains("UILabel"))
        XCTAssertTrue(r.resultJSON().contains("\"class\": \"<private>\""))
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
    }
}
