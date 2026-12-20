// SPDX-License-Identifier: Apache-2.0
import Foundation

public struct Report: Equatable, Sendable {
    /// The version of the JSON document; tools/api-usage/README.md describes each version.
    public static let jsonVersion = 1

    public struct Row: Equatable, Sendable {
        public var key: String
        public var references: Int
        public var apps: Int
        /// For a member written without a type: the apps that declare a member of that name.
        public var declaringApps: Int
    }

    public var apps: [AppTally]
    /// The apps taken out of the targets (PROMPT.md §9.2); they are named and not tallied.
    public var removed: [String]

    public init(apps: [AppTally], removed: [String] = []) {
        self.apps = apps.sorted { $0.name < $1.name }
        self.removed = removed.sorted()
    }

    static let appsHeading = "## Apps"
    static let totalCell = "**Total**"

    /// The name and commit of each row of the Apps table in a document `markdown(top:)` wrote;
    /// nil when the text has no such table ending in its Total row.
    public static func pins(inMarkdown text: String) -> [Pins.App]? {
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        guard let heading = lines.firstIndex(of: appsHeading), lines.count > heading + 4, lines[heading + 1].isEmpty else {
            return nil
        }
        var rows: [Pins.App] = []
        for line in lines[(heading + 4)...] {
            let cells = line.split(separator: "|", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
            guard line.hasPrefix("| "), cells.count > 3 else {
                return nil
            }
            if cells[1] == totalCell {
                return rows
            }
            rows.append(Pins.App(name: cells[1], commit: cells[2].trimmingCharacters(in: ["`"])))
        }
        return nil
    }

    /// Most referenced first; equal counts in the order of the keys.
    public func rows(_ tally: KeyPath<AppTally, [String: Int]>) -> [Row] {
        var rows: [String: Row] = [:]
        for app in apps {
            for (key, count) in app[keyPath: tally] where count > 0 {
                rows[key, default: Row(key: key, references: 0, apps: 0, declaringApps: 0)].references += count
                rows[key]!.apps += 1
            }
        }
        for key in rows.keys {
            rows[key]!.declaringApps = apps.count(where: { $0.declaredMembers.contains(key) })
        }
        return rows.values.sorted { ($1.references, $0.key) < ($0.references, $1.key) }
    }

    /// Markdown code span for text that may hold any character.
    static func code(_ text: String) -> String {
        var shown = ""
        for scalar in text.unicodeScalars {
            if scalar.properties.generalCategory == .control || scalar == "|" || scalar == "`" || scalar == "\\" {
                shown += "\\u{" + String(scalar.value, radix: 16) + "}"
            } else {
                shown.unicodeScalars.append(scalar)
            }
        }
        return "`" + shown + "`"
    }

    public func markdown(top: Int) -> String {
        var out = """
            # API usage in TARGET_APPS

            Written by `tools/api-usage/run` from the clones under `apps/`, each at the commit
            `apps/PINS.json` pins it to; never edited by hand.
            `tools/api-usage/README.md` says how each number is counted. The counts are syntactic:
            every `#if` branch is read, a capitalized name is taken for a type, the types an app
            declares itself are left out for that app, and a member written after a value (`.name`)
            is counted under its name alone because the type of the value is not known.

            ## Apps

            | App | Pinned commit | Swift files | Swift files not tallied | ObjC sources (.m, .mm) | Headers (.h) | `@objc` | `@objcMembers` | `#selector` | `#if os(iOS)` | `#if canImport(UIKit)` | Symbolic links not followed |
            |---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|

            """
        let columns: [(AppTally) -> Int] = [
            { $0.swiftFiles }, { $0.untallied.count }, { $0.objcSources }, { $0.headers }, { $0.objcAttributes },
            { $0.objcMembersAttributes }, { $0.selectors }, { $0.ifOSiOS }, { $0.ifCanImportUIKit }, { $0.symlinks },
        ]
        for app in apps {
            out += "| \(app.name) | `\(app.commit)` | " + columns.map { String($0(app)) }.joined(separator: " | ") + " |\n"
        }
        out += "| \(Self.totalCell) | | " + columns.map { column in String(apps.reduce(0) { $0 + column($1) }) }.joined(separator: " | ") + " |\n"
        if !removed.isEmpty {
            out += "\nRemoved from the targets and not tallied (`docs/known-gaps.md` says why): "
                + removed.map { Self.code($0) }.joined(separator: ", ") + ".\n"
        }

        let imports = rows(\.imports)
        out += "\n## Imports\n\n\(imports.count) modules.\n\n| Module | Import declarations | Apps |\n|---|---:|---:|\n"
        for row in imports {
            out += "| \(Self.code(row.key)) | \(row.references) | \(row.apps) |\n"
        }

        let types = rows(\.types)
        out += "\n## Type references\n\n\(Self.shown(types.count, top)) types.\n\n| Type | References | Apps |\n|---|---:|---:|\n"
        for row in types.prefix(top) {
            out += "| \(Self.code(row.key)) | \(row.references) | \(row.apps) |\n"
        }

        let members = rows(\.members)
        out += "\n## Member references\n\n\(Self.shown(members.count, top)) members.\n\n"
        out += "| Member | References | Apps | Apps declaring a member of that name |\n|---|---:|---:|---:|\n"
        for row in members.prefix(top) {
            out += "| \(Self.code(row.key)) | \(row.references) | \(row.apps) | \(row.declaringApps) |\n"
        }

        out += "\n## Swift files not tallied\n\n"
        let untallied = apps.flatMap { app in app.untallied.map { "- \(Self.code(app.name + "/" + $0.path)): \($0.reason)\n" } }
        out += untallied.isEmpty ? "None.\n" : untallied.joined()
        return out
    }

    private static func shown(_ count: Int, _ top: Int) -> String {
        count > top ? "The \(top) most referenced of \(count)" : "All \(count)"
    }

    public func json(sourceTallies: Bool = false) throws -> Data {
        let document: [String: Any] = [
            "version": Self.jsonVersion,
            "removed": removed,
            "apps": apps.map { app -> [String: Any] in
                var row: [String: Any] = [
                    "name": app.name,
                    "commit": app.commit,
                    "swiftFiles": app.swiftFiles,
                    "untallied": app.untallied.map { ["path": $0.path, "reason": $0.reason] },
                    "objcSources": app.objcSources,
                    "headers": app.headers,
                    "symlinks": app.symlinks,
                    "objcAttributes": app.objcAttributes,
                    "objcMembersAttributes": app.objcMembersAttributes,
                    "selectors": app.selectors,
                    "ifOSiOS": app.ifOSiOS,
                    "ifCanImportUIKit": app.ifCanImportUIKit,
                    "imports": app.imports,
                    "types": app.types,
                    "members": app.members,
                    "declaredMembers": app.declaredMembers.sorted(),
                ]
                if sourceTallies {
                    row["propertyTypes"] = app.propertyTypes.mapValues { $0.sorted() }
                }
                return row
            },
        ]
        return try JSONSerialization.data(withJSONObject: document, options: [.sortedKeys, .prettyPrinted]) + Data("\n".utf8)
    }
}
