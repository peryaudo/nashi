# SPDX-License-Identifier: Apache-2.0
"""The system's SQLite on the Nashi target, as the module SQLite3 and as <sqlite3.h> (ADR-0350)."""
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT, HERE, MANIFEST, REPOSITORY

# Makes a table in the database at the path `path`, writes a row, closes, opens again and prints it.
ROUND_TRIP = r"""
let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

func check(_ code: Int32, _ expected: Int32 = SQLITE_OK) {
    precondition(code == expected, "SQLite answered \(code)")
}

var database: OpaquePointer?
check(sqlite3_open(path, &database))
check(sqlite3_exec(database, "CREATE TABLE fruit (name TEXT, count INTEGER)", nil, nil, nil))
var insert: OpaquePointer?
check(sqlite3_prepare_v2(database, "INSERT INTO fruit VALUES (?, ?)", -1, &insert, nil))
check(sqlite3_bind_text(insert, 1, "quince", -1, transient))
check(sqlite3_bind_int(insert, 2, 7))
check(sqlite3_step(insert), SQLITE_DONE)
check(sqlite3_finalize(insert))
check(sqlite3_close(database))

check(sqlite3_open(path, &database))
var select: OpaquePointer?
check(sqlite3_prepare_v2(database, "SELECT name, count FROM fruit", -1, &select, nil))
check(sqlite3_step(select), SQLITE_ROW)
print(String(cString: sqlite3_column_text(select, 0)!), sqlite3_column_int(select, 1))
check(sqlite3_step(select), SQLITE_DONE)
check(sqlite3_finalize(select))
check(sqlite3_close(database))
"""

STORE = r"""
import NashiStore

let database = try StoreDatabase(path: path)
try database.close()
try database.close()
do {
    _ = try StoreDatabase(path: path + "/below-a-file")
} catch let error as StoreError {
    print(error.message)
}
"""

OBJECTIVE_C = r"""
#import <Foundation/Foundation.h>
#import <sqlite3.h>
#include <stdio.h>

int main(void) {
    sqlite3 *database = NULL;
    sqlite3_stmt *select = NULL;
    if (sqlite3_open(":memory:", &database) != SQLITE_OK
        || sqlite3_exec(database, "CREATE TABLE fruit (name TEXT); INSERT INTO fruit VALUES ('medlar')",
                        NULL, NULL, NULL) != SQLITE_OK
        || sqlite3_prepare_v2(database, "SELECT name FROM fruit", -1, &select, NULL) != SQLITE_OK
        || sqlite3_step(select) != SQLITE_ROW)
        return 1;
    @autoreleasepool {
        puts((const char *)sqlite3_column_text(select, 0));
    }
    return sqlite3_finalize(select) != SQLITE_OK || sqlite3_close(database) != SQLITE_OK;
}
"""


def run(command, **options):
    return subprocess.run(command, capture_output=True, text=True, timeout=HANG_LIMIT, **options)


class SQLiteTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory(prefix="nashi-sqlite-")
        self.addCleanup(temporary.cleanup)
        self.scratch = Path(temporary.name)
        self.flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())

    def succeed(self, command, **options):
        ended = run(command, **options)
        self.assertEqual(ended.returncode, 0, ended.stderr)
        return ended.stdout

    def needed(self, executable):
        lines = self.succeed(["readelf", "-d", executable]).splitlines()
        libraries = [line.split("[")[1].rstrip("]") for line in lines if "(NEEDED)" in line]
        self.assertIn("libc.so.6", libraries)
        return libraries

    def swift_program(self, name, source):
        (self.scratch / (name + ".swift")).write_text(source)
        executable = self.scratch / name
        self.succeed([self.flags["swiftc"], "-target", self.flags["triple"], "-swift-version", "6",
                      *self.flags["swiftc_flags"], str(self.scratch / (name + ".swift")),
                      *self.flags["link_flags"], "-o", str(executable)])
        return executable

    def test_swift_writes_a_row_and_reads_it_back(self):
        path = json.dumps(str(self.scratch / "fruit.db"))
        program = self.swift_program("fruit", "import SQLite3\nlet path = %s\n" % path + ROUND_TRIP)
        self.assertEqual(self.succeed([program]), "quince 7\n")
        self.assertIn("libsqlite3.so.0", self.needed(program))

    def test_the_store_layer_opens_a_database_on_the_target(self):
        path = json.dumps(str(self.scratch / "made.store"))
        program = self.swift_program("store", "let path = %s\n" % path + STORE)
        self.assertEqual(self.succeed([program]), "unable to open database file\n")
        self.assertTrue((self.scratch / "made.store").is_file())
        self.assertNotIn("libsqlite3.so.0", self.needed(program))
        store_library = REPOSITORY / ".build/nashi-target/NashiStore/lib/libNashiStore.so"
        self.assertIn("libsqlite3.so.0", self.needed(store_library))

    def test_a_program_that_imports_no_sqlite_does_not_link_it(self):
        program = self.swift_program("plain", "import Foundation\nimport SwiftData\nprint(Date(timeIntervalSince1970: 0))\n")
        self.assertNotIn("libsqlite3.so.0", self.needed(program))

    def test_objective_c_includes_the_header_and_links_the_library(self):
        source = self.scratch / "main.m"
        source.write_text(OBJECTIVE_C)
        for name, options in (("textual", []), ("modules", ["-fmodules"])):
            with self.subTest(name):
                executable, compiled = self.scratch / name, self.scratch / (name + ".o")
                self.succeed([self.flags["clang"], "-target", self.flags["triple"], *self.flags["clang_flags"],
                              *options, "-fmodules-cache-path=%s" % (self.scratch / "modules-cache"),
                              "-Wno-unused-command-line-argument", "-Wall", "-Werror", "-fobjc-arc",
                              "-c", str(source), "-o", str(compiled)])
                # As an app target is linked: by swiftc, with no word about SQLite.
                self.succeed([self.flags["swiftc"], "-target", self.flags["triple"], *self.flags["swiftc_flags"],
                              str(compiled), *self.flags["link_flags"], "-lFoundation", "-o", str(executable)])
                self.assertEqual(self.succeed([executable]), "medlar\n")
                self.assertIn("libsqlite3.so.0", self.needed(executable))

    def test_an_app_that_nashi_builds_writes_a_row_and_reads_it_back(self):
        package = self.scratch / "Minimal App"
        shutil.copytree(HERE / "MinimalApp", package)
        (package / "Package.swift").write_text(MANIFEST)
        (package / "Sources/MinimalApp/main.swift").write_text(
            "import Foundation\nimport SQLite3\nimport UIKit\n"
            "let path = %s\n" % json.dumps(str(self.scratch / "fruit.db")) + ROUND_TRIP)
        built = self.succeed([REPOSITORY / "nashi", "build", package, "--json"])
        executable = json.loads(built)["executable"]
        self.assertEqual(self.succeed([executable]), "quince 7\n")
        self.assertTrue((self.scratch / "fruit.db").is_file())
        self.assertIn("libsqlite3.so.0", self.needed(executable))


if __name__ == "__main__":
    unittest.main()
