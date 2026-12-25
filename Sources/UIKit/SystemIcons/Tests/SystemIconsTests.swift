// SPDX-License-Identifier: Apache-2.0

import Foundation
import SystemIcons
import XCTest

private let set = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("ThirdParty/material-symbols/" + SystemIconBundle.fileName)

private func bundle() throws -> SystemIconBundle {
    try SystemIconBundle(text: String(contentsOf: set, encoding: .utf8))
}

private func files() -> [(icon: String, filled: Bool, weight: Int)] {
    let entries = SystemIconTable.outlined.values.map { ($0, false) } + SystemIconTable.filled.values.map { ($0, true) }
    let distinct = Set(entries.map { $0.0 + ($0.1 ? "|1" : "|0") })
    return distinct.sorted().flatMap { key in
        SystemIconTable.weights.map { (String(key.dropLast(2)), key.hasSuffix("|1"), $0) }
    }
}

private func drawing(_ file: (icon: String, filled: Bool, weight: Int)) -> String {
    SystemIconTable.fileName(file.icon, filled: file.filled, weight: file.weight)
}

final class SystemIconsTests: XCTestCase {
    func testEveryNameInTheTableHasItsIconInTheSetInEveryWeight() throws {
        XCTAssertEqual(Set(SystemIconTable.outlined.keys).intersection(SystemIconTable.filled.keys), [])
        XCTAssertFalse(files().isEmpty)
        let bundle = try bundle()
        for file in files() {
            let text = try XCTUnwrap(bundle.files[drawing(file)], drawing(file))
            XCTAssertNoThrow(try SystemIconOutline(svg: String(text)), drawing(file))
        }
    }

    func testTheSetHoldsTheIconsOfTheTableAndNoOthers() throws {
        XCTAssertEqual(try bundle().files.keys.sorted(), files().map { drawing($0) }.sorted())
    }

    func testEveryLineKeepsItsUpstreamPath() throws {
        let lines = try String(contentsOf: set, encoding: .utf8).split(separator: "\n").dropFirst()
        let paths = lines.map { String($0.prefix { $0 != "\t" }) }
        XCTAssertEqual(paths, paths.sorted())
        for path in paths {
            let parts = path.split(separator: "/")
            XCTAssertEqual(parts.count, 5, path)
            XCTAssertTrue(path.hasPrefix("symbols/web/") && parts[3] == "materialsymbolsrounded"
                          && parts[4].hasPrefix(parts[2] + "_"), path)
        }
    }

    func testMalformedBundlesAreRefused() {
        let line = "a/b.svg\tx\n"
        XCTAssertEqual(try SystemIconBundle(text: "nashi-icon-bundle 1\n" + line).files, ["b.svg": "x"])
        for text in ["", line, "nashi-icon-bundle 2\n" + line, "nashi-icon-bundle 1\na/b.svg\tx",
                     "nashi-icon-bundle 1\n" + line + line, "nashi-icon-bundle 1\n" + line + "c/b.svg\ty\n",
                     "nashi-icon-bundle 1\n\n", "nashi-icon-bundle 1\nb.svg x\n",
                     "nashi-icon-bundle 1\nb.svg\tx\ty\n", "nashi-icon-bundle 1\nb.png\tx\n"] {
            XCTAssertThrowsError(try SystemIconBundle(text: text), text)
        }
    }

    func testNoIconNamedForAnApplePlatformIsTaken() {
        for name in Set(files().map(\.icon)) {
            XCTAssertFalse(name.hasPrefix("ios") || name.contains("_ios") || name.contains("iphone")
                           || name.hasSuffix("_mac") || name.contains("ipad") || name.contains("apple"), name)
        }
    }

    func testTheMarksOfControlsAndOfTheStatusBarAreInTheTable() {
        let expected: [(String, String, Bool)] = [
            ("magnifyingglass", "search", false), ("xmark.circle.fill", "cancel", true), ("xmark", "close", false),
            ("chevron.right", "chevron_right", false), ("chevron.left", "chevron_left", false),
            ("cellularbars", "signal_cellular_4_bar", true), ("wifi", "wifi", false), ("battery.100percent", "battery_android_full", true), ("battery.100", "battery_android_full", true),
        ]
        for (name, icon, filled) in expected {
            let entry = SystemIconTable.icon(for: name)
            XCTAssertEqual(entry?.icon, icon, name)
            XCTAssertEqual(entry?.filled, filled, name)
        }
        XCTAssertTrue(SystemIconTable.mirrored.allSatisfy { SystemIconTable.icon(for: $0) != nil })
        XCTAssertNil(SystemIconTable.icon(for: "no.such.name"))
        XCTAssertNil(SystemIconTable.icon(for: "Xmark"))
    }

    func testEveryBatteryNameTakesAFormThatLiesOnItsSide() {
        let names = (Array(SystemIconTable.outlined.keys) + SystemIconTable.filled.keys).filter { $0.hasPrefix("battery.") }
        XCTAssertFalse(names.isEmpty)
        for name in names {
            XCTAssertEqual(SystemIconTable.icon(for: name)?.icon.hasPrefix("battery_android_"), true, name)
        }
    }

    func testTheSpeakersWithWavesShowTheSetsMostWaves() {
        for name in ["speaker.wave.2", "speaker.wave.2.fill", "speaker.wave.3", "speaker.wave.3.fill"] {
            XCTAssertEqual(SystemIconTable.icon(for: name)?.icon, "volume_up", name)
        }
        XCTAssertEqual(SystemIconTable.icon(for: "speaker.wave.2.fill")?.filled, true)
    }

    func testFileNamesAreTheSets() {
        XCTAssertEqual(SystemIconTable.fileName("close", filled: false, weight: 400), "close_24px.svg")
        XCTAssertEqual(SystemIconTable.fileName("close", filled: true, weight: 400), "close_fill1_24px.svg")
        XCTAssertEqual(SystemIconTable.fileName("close", filled: false, weight: 100), "close_wght100_24px.svg")
        XCTAssertEqual(SystemIconTable.fileName("close", filled: true, weight: 700), "close_wght700fill1_24px.svg")
    }

    func testEveryPathCommandIsRead() throws {
        typealias P = SystemIconOutline.Point
        XCTAssertEqual(try SystemIconOutline.segments(of: "M1 2 3 4L5-6H7h1V8v-2Z"),
                       [.move(P(1, 2)), .line(P(3, 4)), .line(P(5, -6)), .line(P(7, -6)), .line(P(8, -6)),
                        .line(P(8, 8)), .line(P(8, 6)), .close])
        XCTAssertEqual(try SystemIconOutline.segments(of: "m1,1 2 2l.5.5Zm1 1"),
                       [.move(P(1, 1)), .line(P(3, 3)), .line(P(3.5, 3.5)), .close, .move(P(2, 2))])
        XCTAssertEqual(try SystemIconOutline.segments(of: "M0 0Q1 1 2 0T4 0t2 0q1 1 2 0"),
                       [.move(P(0, 0)), .quad(control: P(1, 1), end: P(2, 0)), .quad(control: P(3, -1), end: P(4, 0)),
                        .quad(control: P(5, 1), end: P(6, 0)), .quad(control: P(7, 1), end: P(8, 0))])
        // After anything but a curve, T bends at the current point.
        XCTAssertEqual(try SystemIconOutline.segments(of: "M1 1T3 3"),
                       [.move(P(1, 1)), .quad(control: P(1, 1), end: P(3, 3))])
    }

    func testMalformedPathsAndFilesAreRefused() {
        for data in ["", "L1 1", "1 2", "M1", "M1 2C1 1 2 2 3 3", "M0 0A1 1 0 0 0 2 2", "M0 0Z1 1", "M1e3 0", "Mnan 0",
                     "M" + String(repeating: "9", count: 400) + " 0"] {
            XCTAssertThrowsError(try SystemIconOutline.segments(of: Substring(data)), data)
        }
        let path = "<path d=\"M0 0H1V1Z\"/>"
        XCTAssertNoThrow(try SystemIconOutline(svg: "<svg width=\"24\" height=\"24\">\(path)</svg>\n"))
        for svg in ["", "<svg>\(path)</svg>", "<svg width=\"0\" height=\"24\">\(path)</svg>",
                    "<svg viewBox=\"0 0 1e999 1\">\(path)</svg>", "<svg viewBox=\"0 0 24\">\(path)</svg>",
                    "<svg width=\"24\" height=\"24\" transform=\"x\">\(path)</svg>",
                    "<svg width=\"24\" height=\"24\">\(path)\(path)</svg>",
                    "<svg width=\"24\" height=\"24\"><path d=\"M0 0\" opacity=\"0\"/></svg>",
                    "<svg width=\"24\" height=\"24\"></svg>"] {
            XCTAssertThrowsError(try SystemIconOutline(svg: svg), svg)
        }
    }
}
