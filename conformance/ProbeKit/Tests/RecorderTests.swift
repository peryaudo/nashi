// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest
@testable import ProbeKit

final class RecorderTests: XCTestCase {
    private let png = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00])

    private func records(_ r: Recorder, file: StaticString = #filePath, line: UInt = #line) throws -> [JSONValue] {
        guard case .object(let document) = try r.document(), case .array(let records)? = document["records"] else {
            XCTFail("unexpected document", file: file, line: line)
            return []
        }
        return records
    }

    func testResultDocument() throws {
        let r = Recorder(probeID: "Combine/Operators/map_basic")
        r.record("values", [2, 4, 6])
        r.record("ratio", 1.0 / 3.0)
        r.record("nothing", nil)
        r.record("frame", CGRect(x: 1, y: 2, width: 3, height: 4.5), as: .geometry)
        r.record("limits", [Double.infinity, -Double.infinity, Double.nan])
        let expected = """
            {
              "probe": "Combine/Operators/map_basic",
              "records": [
                {
                  "key": "values",
                  "kind": "value",
                  "value": [2, 4, 6]
                },
                {
                  "key": "ratio",
                  "kind": "value",
                  "value": 0.333333
                },
                {
                  "key": "nothing",
                  "kind": "value",
                  "value": null
                },
                {
                  "key": "frame",
                  "kind": "geometry",
                  "value": [1.0, 2.0, 3.0, 4.5]
                },
                {
                  "key": "limits",
                  "kind": "value",
                  "value": ["+Infinity", "-Infinity", "NaN"]
                }
              ],
              "schema": 1,
              "screenshots": []
            }

            """
        XCTAssertEqual(r.resultJSON(), expected)
        let parsed = try JSONSerialization.jsonObject(with: Data(r.resultJSON().utf8)) as? [String: Any]
        XCTAssertEqual(parsed?["probe"] as? String, "Combine/Operators/map_basic")
        XCTAssertEqual(jsonNumber(parsed?["schema"]), 1)
        XCTAssertEqual((parsed?["records"] as? [[String: Any]])?.count, 5)
    }

    func testRecordsKeepTheirOrder() throws {
        let r = Recorder(probeID: "M/A/p")
        for key in ["z", "a", "m", "b"] {
            r.record(key, key)
        }
        guard case .object(let document) = r.result, case .array(let recorded)? = document["records"] else {
            return XCTFail("unexpected document")
        }
        XCTAssertEqual(try records(r), recorded)
        XCTAssertEqual(recorded.first, .object(["key": .string("z"), "kind": .string("value"), "value": .string("z")]))
        XCTAssertEqual(recorded.compactMap { record -> JSONValue? in
            if case .object(let members) = record { return members["key"] }
            return nil
        }, [.string("z"), .string("a"), .string("m"), .string("b")])
    }

    func testTwoRunsGiveTheSameBytes() {
        func run() -> String {
            let r = Recorder(probeID: "M/A/p")
            r.record("d", ["b": 0.1 + 0.2, "a": 1e-9, "c": -2.5])
            r.record("s", "é\n")
            return r.resultJSON()
        }
        XCTAssertEqual(run(), run())
        XCTAssertTrue(run().contains("\"a\": 0.0,"))
        XCTAssertTrue(run().contains("\"b\": 0.3,"))
        XCTAssertTrue(run().hasSuffix("}\n"))
    }

    func testRecordKinds() throws {
        let r = Recorder(probeID: "M/A/p")
        r.record("plain", 1)
        r.record("position", CGPoint(x: 1, y: 2), as: .geometry)
        r.record("fill", [1, 0, 0.5, 1], as: .color)
        r.record("pixels", ["inside": [1.0, 0.0, 0.0, 1.0], "outside": [0, 0, 0, 0]], as: .sample)
        let kinds = try records(r).compactMap { record -> JSONValue? in
            if case .object(let members) = record { return members["kind"] }
            return nil
        }
        XCTAssertEqual(kinds, [.string("value"), .string("geometry"), .string("color"), .string("sample")])
    }

    /// A kind with a tolerance needs numbers, and sampled components are 0...1: bytes, negative
    /// values, and non-finite values would never compare within 2/255.
    func testAValueThatDoesNotFitItsKindIsRejected() throws {
        let r = Recorder(probeID: "M/A/p")
        assertFails("record(\"g\"): a geometry record must contain a number") { try r.checkedRecord("g", "wide", as: .geometry) }
        assertFails("record(\"c\"): a color record must contain a number") { try r.checkedRecord("c", nil, as: .color) }
        assertFails("record(\"s\"): a sample record must contain a number") { try r.checkedRecord("s", [String](), as: .sample) }
        assertFails("must lie in 0...1, not 255.0") { try r.checkedRecord("s", [255, 0, 0, 255], as: .sample) }
        assertFails("must lie in 0...1, not -0.5") { try r.checkedRecord("s", [0.5, -0.5], as: .sample) }
        assertFails("must lie in 0...1, not nan") { try r.checkedRecord("s", [0.5, Double.nan], as: .sample) }
        assertFails("must lie in 0...1, not inf") { try r.checkedRecord("s", [Double.infinity], as: .sample) }
        assertFails("must lie in 0...1, not 1.5") { try r.checkedRecord("s", ["deep": [[1.5]]], as: .sample) }
        // A rejected record leaves nothing behind, and its key stays free.
        assertFails("recorded nothing") { _ = try r.document() }
        try r.checkedRecord("s", [0, 1, 0.5], as: .sample)
        XCTAssertEqual(try records(r).count, 1)
    }

    /// A tolerance cannot apply to a number that is not finite, so no kind that has one takes it.
    /// As a plain value it is recorded, as the strings of the comparator's contract.
    func testANonFiniteNumberFitsOnlyAPlainValue() throws {
        let r = Recorder(probeID: "M/A/p")
        let nonFinite: [Double] = [.nan, .infinity, -.infinity]
        for number in nonFinite {
            assertFails("record(\"g\"): a geometry record is compared with a tolerance, which \(number) cannot have") {
                try r.checkedRecord("g", [0, number, 1, 1], as: .geometry)
            }
            assertFails("record(\"c\"): a color record is compared with a tolerance, which \(number) cannot have") {
                try r.checkedRecord("c", ["fill": [1, 0, number, 1]], as: .color)
            }
            assertFails("must lie in 0...1, not \(number)") { try r.checkedRecord("s", [number], as: .sample) }
        }
        assertFails("a geometry record is compared with a tolerance, which inf cannot have") {
            try r.checkedRecord("g", CGRect.null, as: .geometry)
        }
        assertFails("recorded nothing") { _ = try r.document() }
        try r.checkedRecord("null", CGRect.null)
        try r.checkedRecord("limits", nonFinite)
        XCTAssertEqual(try records(r).count, 2)
        XCTAssertTrue(r.resultJSON().contains("\"value\": [\"NaN\", \"+Infinity\", \"-Infinity\"]"), r.resultJSON())
        XCTAssertTrue(r.resultJSON().contains("\"value\": [\"+Infinity\", \"+Infinity\", 0.0, 0.0]"), r.resultJSON())
    }

    /// The comparator requires `source_sha256` of every golden and result (tools/comparator/README.md,
    /// "Documents"): 64 lowercase hexadecimal digits.
    func testTheDocumentCarriesTheSourceDigestTheHostGives() throws {
        let digest = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
        let r = Recorder(probeID: "Combine/Operators/map_basic")
        r.record("values", [2, 4, 6])
        let expected = """
            {
              "probe": "Combine/Operators/map_basic",
              "records": [
                {
                  "key": "values",
                  "kind": "value",
                  "value": [2, 4, 6]
                }
              ],
              "schema": 1,
              "screenshots": [],
              "source_sha256": "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
            }

            """
        XCTAssertEqual(r.resultJSON(sourceSHA256: digest), expected)
        XCTAssertFalse(r.resultJSON().contains("source_sha256"))
        let short = String(digest.dropLast())
        let malformed: [String] = [
            "", "abc", short, "\(digest)0", digest.uppercased(), "\(short)g",
            "\(short) ", "\(short)\n", "\(digest.dropLast(2))é",
            "sha256:\(digest.dropLast(7))", "\(short)\u{0661}",
        ]
        XCTAssertEqual(malformed.map(\.unicodeScalars.count), [0, 3, 63, 65, 64, 64, 64, 64, 63, 64, 64])
        for text in malformed {
            assertFails("is not 64 lowercase hexadecimal digits") { _ = try r.document(sourceSHA256: text) }
        }
        let empty = Recorder(probeID: "M/A/p")
        assertFails("the probe M/A/p recorded nothing") { _ = try empty.document(sourceSHA256: digest) }
    }

    /// The document against the contract both sides cite (tools/comparator/README.md, "Documents"
    /// and "Record kinds"): `probe` is the id, `schema` is 1, every record has a non-empty key
    /// recorded once, a kind of the contract's table, and a value; a text record has the stated
    /// shape; a snapshot node has a string `class` and an array `children`.
    func testTheDocumentIsWhatTheComparatorContractDescribes() throws {
        let contractKinds: Set<String> = ["value", "geometry", "color", "sample", "text", "snapshot"]
        XCTAssertEqual(Recorder.schemaVersion, 1)
        XCTAssertTrue(contractKinds.isSuperset(of: [RecordKind.value, .geometry, .color, .sample].map { $0.rawValue }))

        let r = Recorder(probeID: "UIKit/UIView/contract", publicClassNames: ["UIView"])
        r.record("plain", ["count": 2, "ratio": 2.0] as [String: Any])
        r.record("frame", CGRect(x: 0, y: 0, width: 10, height: 20), as: .geometry)
        r.record("fill", [1, 0, 0, 1], as: .color)
        r.record("pixel", [0.0, 1.0], as: .sample)
        r.record("fit", text: TextMeasurement(lines: [.init(location: 0, length: 2, width: 9.5, height: 12)], width: 9.5, height: 12))
        let leaf = SnapshotNode(
            className: "UIView", frame: [0, 0, 1, 1], bounds: [0, 0, 1, 1], rootFrame: [0, 0, 1, 1], isHidden: false, alpha: 1,
            backgroundColor: .absent, tintColor: .absent, text: nil,
            layer: SnapshotLayer(position: [0.5, 0.5], bounds: [0, 0, 1, 1], transform: [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1], cornerRadius: 0, opacity: 1),
            accessibility: nil, accessibilityElements: nil, children: [])
        var root = leaf
        root.className = "NotDocumented"
        root.children = [leaf]
        try r.recordSnapshot("tree", root: root)

        let digest = String(repeating: "ab", count: 32)
        let text = r.resultJSON(sourceSHA256: digest)
        let document = try XCTUnwrap(try JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any])
        XCTAssertEqual(Set(document.keys), ["probe", "schema", "source_sha256", "records", "screenshots"])
        XCTAssertEqual(document["probe"] as? String, "UIKit/UIView/contract")
        XCTAssertEqual(jsonNumber(document["schema"]), 1)
        XCTAssertEqual(document["source_sha256"] as? String, digest)
        XCTAssertTrue(text.contains("\"schema\": 1,\n"), "the schema must be written as an integer")
        let recorded = try XCTUnwrap(document["records"] as? [[String: Any]])
        XCTAssertEqual(recorded.count, 6)
        var keys: Set<String> = []
        for record in recorded {
            XCTAssertEqual(Set(record.keys), ["key", "kind", "value"])
            let key = try XCTUnwrap(record["key"] as? String)
            XCTAssertFalse(key.isEmpty)
            XCTAssertTrue(keys.insert(key).inserted, key)
            XCTAssertTrue(contractKinds.contains(try XCTUnwrap(record["kind"] as? String)), key)
        }
        XCTAssertEqual(recorded.map { $0["kind"] as? String }, ["value", "geometry", "color", "sample", "text", "snapshot"])
        // An integer and a floating-point number are different types to the comparator.
        XCTAssertTrue(text.contains("\"count\": 2,\n"), text)
        XCTAssertTrue(text.contains("\"ratio\": 2.0\n"), text)

        let fit = try XCTUnwrap(recorded[4]["value"] as? [String: Any])
        XCTAssertEqual(Set(fit.keys), ["lines", "width", "height"])
        let line = try XCTUnwrap((fit["lines"] as? [[String: Any]])?.first)
        XCTAssertEqual(Set(line.keys), ["range", "width", "height"])
        XCTAssertEqual((line["range"] as? [Any])?.map { jsonNumber($0) }, [0, 2])
        XCTAssertTrue(text.contains("\"range\": [0, 2],\n"), "a range is two integers")

        let tree = try XCTUnwrap(recorded[5]["value"] as? [String: Any])
        XCTAssertEqual(tree["class"] as? String, "<private>")
        let children = try XCTUnwrap(tree["children"] as? [[String: Any]])
        XCTAssertEqual(children.first?["class"] as? String, "UIView")
        XCTAssertNotNil(children.first?["children"] as? [Any])
        XCTAssertEqual((children.first?["rootFrame"] as? [Any])?.map { jsonNumber($0) }, [0, 0, 1, 1])
        XCTAssertEqual((children.first?["frame"] as? [Any])?.map { jsonNumber($0) }, [0, 0, 1, 1])
        XCTAssertEqual(((children.first?["layer"] as? [String: Any])?["position"] as? [Any])?.map { jsonNumber($0) }, [0.5, 0.5])
    }

    func testTextMeasurement() throws {
        let r = Recorder(probeID: "CoreText/Lines/wrap")
        r.record("fit", text: TextMeasurement(
            lines: [.init(location: 0, length: 5, width: 40.25, height: 12), .init(location: 5, length: 3, width: 24.1234567, height: 12)],
            width: 40.25, height: 24))
        r.record("empty", text: TextMeasurement(lines: [], width: 0, height: 0))
        let expected = """
            {
              "probe": "CoreText/Lines/wrap",
              "records": [
                {
                  "key": "fit",
                  "kind": "text",
                  "value": {
                    "height": 24.0,
                    "lines": [
                      {
                        "height": 12.0,
                        "range": [0, 5],
                        "width": 40.25
                      },
                      {
                        "height": 12.0,
                        "range": [5, 3],
                        "width": 24.123457
                      }
                    ],
                    "width": 40.25
                  }
                },
                {
                  "key": "empty",
                  "kind": "text",
                  "value": {
                    "height": 0.0,
                    "lines": [],
                    "width": 0.0
                  }
                }
              ],
              "schema": 1,
              "screenshots": []
            }

            """
        XCTAssertEqual(r.resultJSON(), expected)
    }

    func testATextMeasurementWithAnImpossibleMemberIsRejected() {
        let r = Recorder(probeID: "M/A/p")
        func measurement(width: Double = 1, height: Double = 1, location: Int = 0, length: Int = 1, lineWidth: Double = 1, lineHeight: Double = 1) -> TextMeasurement {
            TextMeasurement(lines: [.init(location: location, length: length, width: lineWidth, height: lineHeight)], width: width, height: height)
        }
        assertFails("record(\"t\"): the width of a text measurement must be a finite number of at least zero, not nan") {
            try r.checkedRecord("t", text: measurement(width: .nan))
        }
        assertFails("the height of a text measurement") { try r.checkedRecord("t", text: measurement(height: .infinity)) }
        assertFails("the width of a text measurement") { try r.checkedRecord("t", text: measurement(width: -1)) }
        assertFails("the width of line 0") { try r.checkedRecord("t", text: measurement(lineWidth: -.infinity)) }
        assertFails("the height of line 0") { try r.checkedRecord("t", text: measurement(lineHeight: .nan)) }
        assertFails("the range of line 0") { try r.checkedRecord("t", text: measurement(location: -1)) }
        assertFails("the range of line 0") { try r.checkedRecord("t", text: measurement(length: -1)) }
        assertFails("recorded nothing") { _ = try r.document() }
    }

    func testProbeIDsMustBeModuleAreaName() {
        for id in ["Combine/Operators/map_basic", "A/B/c", "UIKit/UIView_2/frame_1"] {
            XCTAssertNoThrow(try Recorder.check(probeID: id), id)
        }
        for id in ["", "p", "A/B", "A/B/c/d", "A//c", "/B/c", "A/B/", "A/B/c.swift", "A/B/c d", "A/../c", "A/B/é", "A/B/c\n", "A\\B\\c"] {
            assertFails("is not <Module>/<Area>/<name>") { try Recorder.check(probeID: id) }
        }
    }

    func testKeysMustBeNonEmptyAndUnique() throws {
        let r = Recorder(probeID: "M/A/p")
        try r.checkedRecord("same", 1)
        assertFails("the key \"same\" was recorded twice") { try r.checkedRecord("same", 1) }
        assertFails("the key \"same\" was recorded twice") { try r.checkedRecord("same", [0.5], as: .color) }
        assertFails("the key \"same\" was recorded twice") { try r.checkedRecord("same", text: TextMeasurement(lines: [], width: 0, height: 0)) }
        assertFails("the key \"same\" was recorded twice") { try r.appendScreenshot(key: "same", png: png) }
        assertFails("a key must not be empty") { try r.checkedRecord("", 1) }
        assertFails("a key must not be empty") { try r.checkedRecord("", text: TextMeasurement(lines: [], width: 0, height: 0)) }
        XCTAssertEqual(try records(r).count, 1)
        XCTAssertTrue(r.screenshots.isEmpty)
    }

    func testAValueThatIsNotJSONIsRejected() {
        let r = Recorder(probeID: "M/A/p")
        assertFails("record(\"bad\"): the value at $[1], of type Date, cannot be made into JSON") {
            try r.checkedRecord("bad", [1, Date(timeIntervalSinceReferenceDate: 0)] as [Any])
        }
        assertFails("recorded nothing") { _ = try r.document() }
    }

    func testAProbeThatRecordedNothingHasNoDocument() throws {
        let r = Recorder(probeID: "M/A/p")
        assertFails("the probe M/A/p recorded nothing") { _ = try r.document() }
        // A screenshot is not a record: it is never compared.
        try r.appendScreenshot(key: "shot", png: png)
        assertFails("the probe M/A/p recorded nothing") { _ = try r.document() }
    }

    func testScreenshotsAreListedApartFromRecords() throws {
        let r = Recorder(probeID: "M/A/p")
        r.record("value", 1)
        try r.appendScreenshot(key: "after-tap_1.final", png: png)
        guard case .object(let document) = r.result, case .array(let recorded)? = document["records"] else {
            return XCTFail("unexpected document")
        }
        XCTAssertEqual(recorded.count, 1)
        XCTAssertEqual(try r.document(), r.result)
        XCTAssertEqual(document["screenshots"], .array([.string("after-tap_1.final")]))
        XCTAssertEqual(r.screenshots.map { $0.key }, ["after-tap_1.final"])
        XCTAssertEqual(r.screenshots.first?.png, png)
    }

    func testScreenshotKeysAreFileNames() throws {
        let r = Recorder(probeID: "M/A/p")
        for key in ["../escape", "a/b", "a b", ".hidden", "..", "é", "a\\b", "a\0b", "a:b"] {
            assertFails("a screenshot key becomes a file name") { try r.appendScreenshot(key: key, png: png) }
        }
        assertFails("a key must not be empty") { try r.appendScreenshot(key: "", png: png) }
        try r.appendScreenshot(key: "Shot", png: png)
        assertFails("another screenshot has this name, apart from letter case") { try r.appendScreenshot(key: "shot", png: png) }
        assertFails("another screenshot has this name, apart from letter case") { try r.appendScreenshot(key: "SHOT", png: png) }
        XCTAssertEqual(r.screenshots.map { $0.key }, ["Shot"])
        // A key refused as a screenshot is still free for a record.
        try r.checkedRecord("shot", 1)
    }

    func testAScreenshotThatIsNotAPNGIsRejected() {
        let r = Recorder(probeID: "M/A/p")
        assertFails("screenshot(\"s\"): the image is not a PNG (0 bytes)") { try r.appendScreenshot(key: "s", png: Data()) }
        assertFails("the image is not a PNG (2 bytes)") { try r.appendScreenshot(key: "s", png: Data([0x89, 0x50])) }
        assertFails("the image is not a PNG") { try r.appendScreenshot(key: "s", png: Data("GIF89a-not-a-png".utf8)) }
        XCTAssertTrue(r.screenshots.isEmpty)
    }

    func testRecordingFromSeveralThreadsLosesNothing() throws {
        let r = Recorder(probeID: "M/A/p")
        DispatchQueue.concurrentPerform(iterations: 200) { index in
            r.record("k\(index)", index)
        }
        guard case .object(let document) = r.result, case .array(let recorded)? = document["records"] else {
            return XCTFail("unexpected document")
        }
        XCTAssertEqual(recorded.count, 200)
        XCTAssertEqual(Set(recorded.map { $0.serialized() }).count, 200)
    }

    // The public entry points stop the probe; a misuse never becomes a document.

    func testRecordingAKeyTwiceStopsTheProbe() throws {
        try assertStops("the key \"same\" was recorded twice", in: self) {
            let r = Recorder(probeID: "M/A/p")
            r.record("same", 1)
            r.record("same", 2)
        }
    }

    func testAValueThatIsNotJSONStopsTheProbe() throws {
        try assertStops("record(\"bad\"): the value at $[1], of type Date, cannot be made into JSON", in: self) {
            Recorder(probeID: "M/A/p").record("bad", [1, Date(timeIntervalSinceReferenceDate: 0)] as [Any])
        }
    }

    func testAScreenshotKeyCollidingWithARecordStopsTheProbe() throws {
        let png = self.png
        try assertStops("the key \"same\" was recorded twice", in: self) {
            let r = Recorder(probeID: "M/A/p")
            r.record("same", 1)
            stopOnError { try r.appendScreenshot(key: "same", png: png) }
        }
    }

    func testAScreenshotKeyThatIsNotAFileNameStopsTheProbe() throws {
        let png = self.png
        try assertStops("a screenshot key becomes a file name", in: self) {
            let r = Recorder(probeID: "M/A/p")
            stopOnError { try r.appendScreenshot(key: "../escape", png: png) }
        }
    }

    func testAMalformedSourceDigestStopsTheRun() throws {
        try assertStops("the source SHA-256 \"abc\" is not 64 lowercase hexadecimal digits", in: self) {
            let r = Recorder(probeID: "M/A/p")
            r.record("k", 1)
            _ = r.resultJSON(sourceSHA256: "abc")
        }
    }

    func testAskingForTheResultOfAProbeThatRecordedNothingStopsTheRun() throws {
        try assertStops("the probe M/A/p recorded nothing", in: self) {
            _ = Recorder(probeID: "M/A/p").result
        }
    }

    func testANonFiniteGeometryStopsTheProbe() throws {
        try assertStops("record(\"g\"): a geometry record is compared with a tolerance, which nan cannot have", in: self) {
            Recorder(probeID: "M/A/p").record("g", [0, Double.nan], as: .geometry)
        }
    }

    func testAnAdvanceNestedTooDeeplyStopsTheProbe() throws {
        try assertStops("VirtualClock: more than 16 advances inside one another", in: self) {
            let clock = Recorder(probeID: "M/A/p").clock
            clock.schedule(every: 1) { clock.advance(by: 1) }
            clock.advance(by: 1)
        }
    }

    func testRecordingAValueThatIsNotJSONStopsTheProbe() throws {
        try assertStops("record(\"bad\"): the value at $, of type Date, cannot be made into JSON", in: self) {
            Recorder(probeID: "M/A/p").record("bad", Date(timeIntervalSinceReferenceDate: 0))
        }
    }

    func testAMalformedProbeIDStopsTheRun() throws {
        try assertStops("the probe ID \"map_basic\" is not <Module>/<Area>/<name>", in: self) {
            _ = Recorder(probeID: "map_basic")
        }
    }

    func testAskingForTheDocumentOfAProbeThatRecordedNothingStopsTheRun() throws {
        try assertStops("the probe M/A/p recorded nothing", in: self) {
            _ = Recorder(probeID: "M/A/p").resultJSON()
        }
    }

    func testANonFiniteAdvanceStopsTheProbe() throws {
        try assertStops("an advance of nan seconds is not a representable time", in: self) {
            Recorder(probeID: "M/A/p").clock.advance(by: .nan)
        }
    }

    func testANonFiniteRunLoopDurationStopsTheProbe() throws {
        try assertStops("a duration must be 0...1.0 seconds, not nan", in: self) {
            ProbeRunLoop.run(for: .nan)
        }
    }

    func testANegativeNumberOfRunLoopPassesStopsTheProbe() throws {
        try assertStops("the number of passes must be 0...10000, not -1", in: self) {
            ProbeRunLoop.turn(-1)
        }
    }

    func testTooManyRunLoopPassesStopTheProbe() throws {
        try assertStops("the number of passes must be 0...10000, not 10001", in: self) {
            ProbeRunLoop.turn(ProbeRunLoop.passLimit + 1)
        }
    }

    func testANonFiniteRunLoopTimeoutStopsTheProbe() throws {
        try assertStops("a timeout must be 0...1.0 seconds, not nan", in: self) {
            ProbeRunLoop.run(until: { false }, timeout: .nan)
        }
    }

    func testAnInfiniteRunLoopTimeoutStopsTheProbe() throws {
        try assertStops("a timeout must be 0...1.0 seconds, not inf", in: self) {
            ProbeRunLoop.run(until: { false }, timeout: .infinity)
        }
    }

    func testARunLoopTimeoutAboveTheLongestRunStopsTheProbe() throws {
        try assertStops("a timeout must be 0...1.0 seconds, not 1.5", in: self) {
            ProbeRunLoop.run(until: { false }, timeout: 1.5)
        }
    }

    func testAVirtualClockGoingBackStopsTheProbe() throws {
        try assertStops("the clock cannot go back (advance by -1.0 seconds)", in: self) {
            Recorder(probeID: "M/A/p").clock.advance(by: -1)
        }
    }

    func testANonFiniteDelayStopsTheProbe() throws {
        try assertStops("a delay of nan seconds is not a representable time", in: self) {
            Recorder(probeID: "M/A/p").clock.schedule(after: .nan) {}
        }
    }

    func testAnInfiniteRepeatingIntervalStopsTheProbe() throws {
        try assertStops("an interval of inf seconds is not a representable time", in: self) {
            Recorder(probeID: "M/A/p").clock.schedule(every: .infinity) {}
        }
    }

    func testARepeatingIntervalOfZeroStopsTheProbe() throws {
        try assertStops("a repeating interval must be at least one nanosecond, not 0.0 seconds", in: self) {
            Recorder(probeID: "M/A/p").clock.schedule(every: 0) {}
        }
    }

    func testAnEmptyKeyStopsTheProbe() throws {
        try assertStops("a key must not be empty", in: self) {
            Recorder(probeID: "M/A/p").record("", 1)
        }
    }

    func testAValueThatDoesNotFitItsKindStopsTheProbe() throws {
        try assertStops("record(\"s\"): the components of a sample record must lie in 0...1, not 255.0", in: self) {
            Recorder(probeID: "M/A/p").record("s", [255, 0, 0, 255], as: .sample)
        }
    }

    func testANonFiniteSampleStopsTheProbe() throws {
        try assertStops("must lie in 0...1, not nan", in: self) {
            Recorder(probeID: "M/A/p").record("s", [0.5, Double.nan], as: .sample)
        }
    }

    func testATextMeasurementWithAnImpossibleMemberStopsTheProbe() throws {
        try assertStops("record(\"t\"): the width of a text measurement must be a finite number of at least zero, not nan", in: self) {
            Recorder(probeID: "M/A/p").record("t", text: TextMeasurement(lines: [], width: .nan, height: 0))
        }
    }

    func testARecordNestedTooDeeplyStopsTheProbe() throws {
        try assertStops("nested more than 64 levels deep", in: self) {
            var value: Any = [Any]()
            for _ in 0..<JSONValue.maximumDepth {
                value = [value]
            }
            Recorder(probeID: "M/A/p").record("deep", value)
        }
    }

    func testARecorderHasOneClockOfItsOwn() {
        let recorder = Recorder(probeID: "M/A/p")
        let clock = recorder.clock
        clock.advance(by: 2)
        XCTAssertTrue(recorder.clock === clock)
        XCTAssertEqual(recorder.clock.now, 2)
        let other = Recorder(probeID: "M/A/p")
        XCTAssertFalse(other.clock === clock)
        XCTAssertEqual(other.clock.now, 0)
    }

    func testAPartOfARecorderIsMadeOnceForEachType() {
        final class First {}
        final class Second {}
        let recorder = Recorder(probeID: "M/A/p")
        var made = 0
        let first = recorder.part { () -> First in made += 1; return First() }
        XCTAssertTrue(recorder.part { () -> First in made += 1; return First() } === first)
        _ = recorder.part { () -> Second in made += 1; return Second() }
        XCTAssertTrue(recorder.part { () -> First in made += 1; return First() } === first)
        XCTAssertEqual(made, 2)
    }

    func testALockLetsOneThreadInAtATime() {
        final class Count: @unchecked Sendable {
            var value = 0
        }
        let lock = ProbeLock()
        let count = Count()
        let finished = Log()
        let threads = 8
        let rounds = 20_000
        for _ in 0..<threads {
            let thread = Thread {
                for _ in 0..<rounds {
                    lock.lock()
                    count.value += 1
                    lock.unlock()
                }
                finished.add("done")
            }
            thread.start()
        }
        while finished.all.count < threads {
            Thread.sleep(forTimeInterval: 0.001)
        }
        XCTAssertEqual(count.value, threads * rounds)
    }

    func testRecordsFromManyThreadsAreAllKept() throws {
        let recorder = Recorder(probeID: "M/A/p")
        let finished = Log()
        let threads = 8
        let each = 200
        for thread in 0..<threads {
            let started = Thread {
                for index in 0..<each {
                    recorder.record("t\(thread)_\(index)", index)
                }
                finished.add("done")
            }
            started.start()
        }
        while finished.all.count < threads {
            Thread.sleep(forTimeInterval: 0.001)
        }
        guard case .object(let document) = recorder.result, case .array(let records)? = document["records"] else {
            return XCTFail("the result is not a document")
        }
        XCTAssertEqual(records.count, threads * each)
    }
}
