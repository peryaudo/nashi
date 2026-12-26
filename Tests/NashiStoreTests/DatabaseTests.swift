// SPDX-License-Identifier: Apache-2.0

import Foundation
import NashiStore
import XCTest

final class DatabaseTests: XCTestCase {
    private var directory = URL(fileURLWithPath: "/")

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-store-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: directory)
    }

    func testOpeningMakesTheFileAndClosingTwiceIsQuiet() throws {
        let path = directory.appendingPathComponent("made.store").path
        let database = try StoreDatabase(path: path)
        XCTAssertTrue(FileManager.default.fileExists(atPath: path))
        try database.close()
        try database.close()
    }

    func testAFailureToOpenCarriesSQLitesCodeAndText() {
        for path in [directory.appendingPathComponent("none/such.store").path, directory.path] {
            XCTAssertThrowsError(try StoreDatabase(path: path)) { error in
                XCTAssertEqual((error as? StoreError)?.code, 14)
                XCTAssertEqual((error as? StoreError)?.message, "unable to open database file")
            }
        }
    }

    func testAPathThatSQLiteWouldReadOtherwiseIsRefused() throws {
        for path in ["", directory.path + "/cut\0off"] {
            XCTAssertThrowsError(try StoreDatabase(path: path)) { error in
                XCTAssertEqual((error as? StoreError)?.message, "a database path is not empty and holds no NUL")
            }
        }
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: directory.path), [])
    }
}
