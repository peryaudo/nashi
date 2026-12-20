// SPDX-License-Identifier: Apache-2.0
import Foundation

public enum Command {
    public static let ok: Int32 = 0
    public static let differs: Int32 = 1
    public static let usage: Int32 = 2
    public static let cannot: Int32 = 5

    public static let help = """
        usage: tools/api-usage/run [--apps <dir>] [--pins <file>] [--out <file> | --check <file>] [--json <file>] [--top <n>]

          --apps <dir>    the directory of the clones, <dir>/<app>/src (default: apps)
          --pins <file>   the list of the apps and their commits (default: <dir>/PINS.json)
          --out <file>    where the Markdown tally is written (default: docs/api-usage.md)
          --check <file>  write nothing; compare <file> with the pins and with the Markdown tally;
                          where no pinned app has a clone, with the pins alone, and say so
          --json <file>   also write every count, not only the most referenced, as JSON
          --top <n>       rows in the type and member tables, 1...100000 (default: 300)

        exit status: 0 written, or equal under --check; 1 --check found a difference;
        2 wrong command line; 5 an input or output could not be used, named on standard error.

        """

    struct Options: Equatable {
        var apps = "apps"
        var pins: String? = nil
        var out: String? = nil
        var check: String? = nil
        var json: String? = nil
        var top = 300
    }

    static func parse(_ arguments: [String]) throws -> Options {
        var values: [String: String] = [:]
        var index = 0
        while index < arguments.count {
            let name = arguments[index]
            guard ["--apps", "--pins", "--out", "--check", "--json", "--top"].contains(name) else {
                throw Failure("unknown argument \(name)")
            }
            guard index + 1 < arguments.count, !arguments[index + 1].isEmpty else {
                throw Failure("\(name) needs a value")
            }
            guard values.updateValue(arguments[index + 1], forKey: name) == nil else {
                throw Failure("\(name) is given twice")
            }
            index += 2
        }
        var options = Options()
        options.apps = values["--apps"] ?? options.apps
        options.pins = values["--pins"]
        options.out = values["--out"]
        options.check = values["--check"]
        options.json = values["--json"]
        if options.check != nil && (options.out != nil || options.json != nil) {
            throw Failure("--check writes nothing, so it excludes --out and --json")
        }
        if let top = values["--top"] {
            guard top.allSatisfy({ $0.isASCII && $0.isNumber }), let count = Int(top), (1...100_000).contains(count) else {
                throw Failure("--top takes a whole number from 1 to 100000, not \(top)")
            }
            options.top = count
        }
        return options
    }

    static func write(_ data: Data, to path: String) throws {
        let temporary = path + ".tmp-\(ProcessInfo.processInfo.processIdentifier)"
        do {
            try data.write(to: URL(fileURLWithPath: temporary))
            guard rename(temporary, path) == 0 else {
                throw Failure(String(cString: strerror(errno)))
            }
        } catch {
            try? FileManager.default.removeItem(atPath: temporary)
            throw Failure("\(path) cannot be written (\((error as? Failure)?.message ?? "the file could not be created"))")
        }
    }

    /// Runs the tool; `arguments` excludes the program name. Returns the exit status.
    public static func run(_ arguments: [String], output: (String) -> Void, diagnostics: (String) -> Void) -> Int32 {
        if arguments.count >= 2 && arguments[0] == "--source-tallies" {
            do {
                var files: [AppTally] = []
                let paths = Array(arguments.dropFirst(2))
                let selected = Set(paths)
                guard selected.count == paths.count else { throw Failure("source path is repeated") }
                let tally = try Scan.app(named: "source", commit: "", source: arguments[1],
                                         selectedPaths: paths.isEmpty ? nil : selected) { files = $0 }
                guard tally.untallied.isEmpty, tally.symlinks == 0, tally.objcSources == 0,
                      tally.swiftFiles > 0 else {
                    throw Failure("\(arguments[1]) has no Swift files or has untallied sources: \(tally.untallied)")
                }
                output(String(decoding: try Report(apps: files).json(sourceTallies: true), as: UTF8.self))
                return ok
            } catch {
                diagnostics("api-usage: \(error)\n")
                return cannot
            }
        }
        if arguments == ["--alias-targets"] {
            do {
                output(try AliasTargets.read())
                return ok
            } catch {
                diagnostics("api-usage: \((error as? Failure)?.message ?? "\(error)")\n")
                return cannot
            }
        }
        if arguments == ["--help"] {
            output(help)
            return ok
        }
        let options: Options
        do {
            options = try parse(arguments)
        } catch {
            diagnostics("api-usage: \((error as? Failure)?.message ?? "\(error)")\n" + help)
            return usage
        }
        do {
            let pinsPath = options.pins ?? options.apps + "/PINS.json"
            let pins = try Pins.read(pinsPath)
            var present: Data? = nil
            if let check = options.check {
                guard case .regular(let size) = try entryKind(check), size <= Scan.maximumSwiftBytes,
                    let data = FileManager.default.contents(atPath: check)
                else {
                    throw Failure("\(check) is not a regular file that can be read")
                }
                guard let text = String(data: data, encoding: .utf8), let rows = Report.pins(inMarkdown: text) else {
                    throw Failure("\(check) has no Apps table as this tool writes it")
                }
                if rows != pins.pinned {
                    diagnostics("api-usage: \(check) does not list the apps and commits that \(pinsPath) pins\n")
                    return differs
                }
                if Scan.clones(in: options.apps, pins: pins) == 0 {
                    output("api-usage: \(check) lists the \(rows.count) apps and commits of \(pinsPath); no clone is under \(options.apps), so the counts were not compared\n")
                    return ok
                }
                present = data
            }
            let report = Report(apps: try Scan.apps(in: options.apps, pins: pins), removed: pins.removed)
            for app in report.apps {
                for file in app.untallied {
                    diagnostics("api-usage: not tallied (\(file.reason)): \(options.apps)/\(app.name)/src/\(file.path)\n")
                }
            }
            let markdown = Data(report.markdown(top: options.top).utf8)
            if let json = options.json {
                try write(try report.json(), to: json)
            }
            let files = report.apps.reduce(0) { $0 + $1.swiftFiles }
            let untallied = report.apps.reduce(0) { $0 + $1.untallied.count }
            let summary = "\(report.apps.count) apps, \(files) Swift files tallied, \(untallied) not tallied"
            if let check = options.check {
                if present != markdown {
                    diagnostics("api-usage: \(check) differs from the tally of \(options.apps) (\(summary))\n")
                    return differs
                }
                output("api-usage: \(check) is the tally of \(options.apps) (\(summary))\n")
            } else {
                let out = options.out ?? "docs/api-usage.md"
                try write(markdown, to: out)
                output("api-usage: wrote \(out) (\(summary))\n")
            }
            return ok
        } catch {
            diagnostics("api-usage: \((error as? Failure)?.message ?? "unexpected failure: \(error)")\n")
            return cannot
        }
    }
}
