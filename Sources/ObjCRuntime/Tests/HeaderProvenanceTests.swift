// SPDX-License-Identifier: Apache-2.0

// The headers of the module ObjectiveC (Sources/ObjCRuntime/include) are Nashi's own, under
// Apache-2.0; Apple's runtime (ThirdParty/objc4) is under its own license and stays in its own
// directory (PROMPT.md §2.2 item 4, ADR-0032). These tests read both and fail when a header of
// the module repeats a passage of a file of objc4. They need no toolchain.
//
// What counts as a passage:
//
// - Code. Each file is read without its comments, each line without its white space, and the
//   lines that say nothing by themselves (empty, `#else`, `#endif`, a lone brace) are left out.
//   Three lines that follow each other in a header of the module and also follow each other in
//   one file of objc4 are a passage, whatever they are. The documentation states some runs of
//   declarations in a form that leaves one way to write them; those runs are listed below by
//   their text (`knownShared`), and three lines are excused only inside one of them.
// - Comments. Every comment is read as its words, in lower case. A comment of two words or
//   more that is, as a whole, a comment of objc4 is a passage, and so are six words in a row
//   that a comment of objc4 also has in a row. Line comments on lines that follow each other
//   are read both one by one and as one comment.

import Foundation
import XCTest

private let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
private let moduleHeaders = repository.appendingPathComponent("Sources/ObjCRuntime/include")
private let vendored = repository.appendingPathComponent("ThirdParty/objc4")

private let passageLines = 3
private let phraseWords = 6
private let sourceSuffixes = [".h", ".c", ".m", ".mm", ".cpp", ".s", ".S", ".modulemap"]

/// The runs of declarations that a header of the module shares with objc4 knowingly, by header
/// (ADR-0032 names the documentation page of each). No other three lines may be shared.
private let knownShared: [String: [String]] = [
    "objc/objc.h": ["""
        typedef struct objc_class *Class;
        struct objc_object {
            Class _Nonnull isa OBJC_ISA_AVAILABILITY;
        };
        typedef struct objc_object *id;
        """],
    "objc/runtime.h": ["""
        typedef struct objc_method *Method;
        typedef struct objc_ivar *Ivar;
        typedef struct objc_category *Category;
        typedef struct objc_property *objc_property_t;
        struct objc_method_description {
            SEL _Nullable name;
            char * _Nullable types;
        };
        typedef struct {
            const char * _Nonnull name;
            const char * _Nonnull value;
        } objc_property_attribute_t;
        """],
    "objc/objc-sync.h": ["""
        enum {
            OBJC_SYNC_SUCCESS = 0,
            OBJC_SYNC_NOT_OWNING_THREAD_ERROR = -1
        };
        """],
    "ObjectiveC.modulemap": ["""
        umbrella "objc"
        export *
        module * {
          export *
        }
        """],
]

/// The lines of code of the known runs of one header, as the comparison reads them.
private func knownRuns(of header: String) -> [[String]] {
    (knownShared[header] ?? []).map { ReadSource(Array($0.utf8)).code.map(\.text) }
}

/// One file as the comparison reads it.
struct ReadSource {
    /// The lines of code that say something, without comments and white space, with their line numbers.
    var code: [(line: Int, text: String)] = []
    /// Every comment as its words: each comment by itself, and line comments on adjacent lines together.
    var comments: [(line: Int, words: [String])] = []

    init(_ bytes: [UInt8]) {
        let newline = UInt8(ascii: "\n"), slash = UInt8(ascii: "/"), star = UInt8(ascii: "*"), quote = UInt8(ascii: "\""), backslash = UInt8(ascii: "\\")
        var pieces: [(line: Int, text: [UInt8], isLineComment: Bool, isBehindCode: Bool)] = []
        var current: [UInt8] = []
        var line = 1
        var index = 0
        func isSpace(_ byte: UInt8) -> Bool { byte == 0x20 || byte == 0x09 || byte == 0x0D || byte == 0x0B || byte == 0x0C }
        func endLine() {
            let text = String(decoding: current, as: UTF8.self)
            if !["", "#else", "#endif", "{", "}", "};"].contains(text) { code.append((line, text)) }
            current = []
        }
        while index < bytes.count {
            let byte = bytes[index]
            let next = index + 1 < bytes.count ? bytes[index + 1] : 0
            if byte == slash && next == slash {
                var end = index + 2
                while end < bytes.count && bytes[end] != newline { end += 1 }
                // A line comment behind code on its line begins a comment of its own.
                pieces.append((line, Array(bytes[index + 2 ..< end]), true, !current.isEmpty))
                index = end
            } else if byte == slash && next == star {
                var end = index + 2
                while end < bytes.count && !(bytes[end] == star && end + 1 < bytes.count && bytes[end + 1] == slash) { end += 1 }
                pieces.append((line, Array(bytes[index + 2 ..< end]), false, false))
                // The code before a comment that runs over lines and the code behind it are two lines.
                let lines = bytes[index ..< end].reduce(0) { $0 + ($1 == newline ? 1 : 0) }
                if lines > 0 {
                    endLine()
                    line += lines
                }
                index = min(end + 2, bytes.count)
            } else if byte == quote {
                // A string literal is code to its closing quote or the end of its line.
                current.append(byte)
                index += 1
                while index < bytes.count && bytes[index] != newline {
                    current.append(bytes[index])
                    if bytes[index] == backslash && index + 1 < bytes.count && bytes[index + 1] != newline {
                        current.append(bytes[index + 1])
                        index += 2
                    } else if bytes[index] == quote {
                        index += 1
                        break
                    } else {
                        index += 1
                    }
                }
            } else if byte == newline {
                endLine()
                line += 1
                index += 1
            } else {
                if !isSpace(byte) { current.append(byte) }
                index += 1
            }
        }
        endLine()

        var run: (line: Int, last: Int, words: [String], count: Int)?
        func endRun() {
            if let ended = run, ended.count > 1 { comments.append((ended.line, ended.words)) }
            run = nil
        }
        for piece in pieces {
            let words = ReadSource.words(piece.text)
            if let open = run, piece.isLineComment, !piece.isBehindCode, open.last + 1 == piece.line {
                comments.append((piece.line, words))
                run = (open.line, piece.line, open.words + words, open.count + 1)
            } else {
                endRun()
                comments.append((piece.line, words))
                run = piece.isLineComment ? (piece.line, piece.line, words, 1) : nil
            }
        }
        endRun()
    }

    /// The words of a text: its runs of letters, digits, `_` and `.`, in lower case.
    static func words(_ text: [UInt8]) -> [String] {
        var words: [String] = []
        var word: [UInt8] = []
        for byte in text + [0x20] {
            let lowered = (byte >= 0x41 && byte <= 0x5A) ? byte + 0x20 : byte
            if (lowered >= 0x61 && lowered <= 0x7A) || (lowered >= 0x30 && lowered <= 0x39) || lowered == 0x5F || lowered == 0x2E || lowered >= 0x80 {
                word.append(lowered)
            } else if !word.isEmpty {
                words.append(String(decoding: word, as: UTF8.self))
                word = []
            }
        }
        return words
    }
}

/// The passages of a set of files, and the comparison of another text with them.
struct Passages {
    private(set) var code: [String: String] = [:]
    private(set) var wholeComments: [String: String] = [:]
    private(set) var phrases: [String: String] = [:]

    mutating func add(_ source: ReadSource, named name: String) {
        let lines = source.code.map(\.text)
        if lines.count >= passageLines {
            for start in 0 ... lines.count - passageLines {
                code[lines[start ..< start + passageLines].joined(separator: "\n"), default: name] = name
            }
        }
        for comment in source.comments {
            if comment.words.count >= 2 { wholeComments[comment.words.joined(separator: " "), default: name] = name }
            if comment.words.count >= phraseWords {
                for start in 0 ... comment.words.count - phraseWords {
                    phrases[comment.words[start ..< start + phraseWords].joined(separator: " "), default: name] = name
                }
            }
        }
    }

    /// Where each of `runs` stands in `lines`, every time it does.
    static func places(of runs: [[String]], in lines: [String]) -> [Range<Int>] {
        var places: [Range<Int>] = []
        for run in runs where !run.isEmpty && run.count <= lines.count {
            for start in 0 ... lines.count - run.count where Array(lines[start ..< start + run.count]) == run {
                places.append(start ..< start + run.count)
            }
        }
        return places
    }

    /// What `source` repeats: one line for each passage, naming where it is and the file it is also in.
    /// Three lines of code that lie wholly inside one of the runs `known` are not reported.
    func repeated(by source: ReadSource, named name: String, known: [[String]] = []) -> [String] {
        var found: [String] = []
        if source.code.count >= passageLines {
            let excused = Passages.places(of: known, in: source.code.map(\.text))
            for start in 0 ... source.code.count - passageLines {
                let window = source.code[start ..< start + passageLines]
                if excused.contains(where: { $0.lowerBound <= start && start + passageLines <= $0.upperBound }) { continue }
                if let other = code[window.map(\.text).joined(separator: "\n")] {
                    found.append("\(name):\(window[start].line): three lines of code that are also in \(other)")
                }
            }
        }
        for comment in source.comments {
            if comment.words.count >= 2, let other = wholeComments[comment.words.joined(separator: " ")] {
                found.append("\(name):\(comment.line): a comment that is also a comment of \(other)")
                continue
            }
            guard comment.words.count >= phraseWords else { continue }
            for start in 0 ... comment.words.count - phraseWords {
                if let other = phrases[comment.words[start ..< start + phraseWords].joined(separator: " ")] {
                    found.append("\(name):\(comment.line): six words of a comment that are also in a comment of \(other)")
                    break
                }
            }
        }
        return found
    }
}

/// The regular files below `directory` whose names end like source text, by their paths below it,
/// sorted. A link or anything else that is no regular file and no directory is an error.
private func sources(below directory: URL) throws -> [(name: String, bytes: [UInt8])] {
    var found: [(name: String, bytes: [UInt8])] = []
    func walk(_ url: URL, _ prefix: String) throws {
        for entry in try FileManager.default.contentsOfDirectory(atPath: url.path).sorted() {
            let path = url.appendingPathComponent(entry)
            let type = try FileManager.default.attributesOfItem(atPath: path.path)[.type] as? FileAttributeType
            if type == .typeDirectory {
                try walk(path, prefix + entry + "/")
            } else if type == .typeRegular {
                if sourceSuffixes.contains(where: { entry.hasSuffix($0) }) {
                    found.append((prefix + entry, [UInt8](try Data(contentsOf: path))))
                }
            } else {
                throw TestFailure(description: "\(path.path) is neither a regular file nor a directory")
            }
        }
    }
    try walk(directory, "")
    return found
}

final class HeaderProvenanceTests: XCTestCase {
    /// The public headers of objc4 whose names the headers of the module share.
    private static let namesakes = ["runtime/objc.h", "runtime/objc-api.h", "runtime/message.h", "runtime/runtime.h", "runtime/objc-sync.h",
                                    "runtime/objc-exception.h", "runtime/NSObject.h", "runtime/NSObjCRuntime.h", "runtime/Protocol.h"]

    private static let objc4: Result<(files: [(name: String, bytes: [UInt8])], passages: Passages), TestFailure> = {
        do {
            let files = try sources(below: vendored)
            var passages = Passages()
            for file in files { passages.add(ReadSource(file.bytes), named: "ThirdParty/objc4/" + file.name) }
            return .success((files, passages))
        } catch {
            return .failure(TestFailure(description: "ThirdParty/objc4 could not be read: \(error)"))
        }
    }()

    private func objc4() throws -> (files: [(name: String, bytes: [UInt8])], passages: Passages) {
        try Self.objc4.get()
    }

    func testBothSidesOfTheComparisonAreRead() throws {
        let objc4 = try objc4()
        let names = Set(objc4.files.map(\.name))
        for name in Self.namesakes {
            XCTAssertTrue(names.contains(name), "ThirdParty/objc4/\(name) is not there to compare with")
        }
        XCTAssertGreaterThan(objc4.files.count, 100)
        XCTAssertGreaterThan(objc4.passages.code.count, 1000)
        XCTAssertGreaterThan(objc4.passages.phrases.count, 1000)
        let headers = try sources(below: moduleHeaders).map(\.name)
        XCTAssertEqual(headers, ["ObjectiveC.modulemap", "objc/NSObjCRuntime.h", "objc/NSObject.h", "objc/Protocol.h", "objc/message.h", "objc/objc-api.h",
                                 "objc/objc-exception.h", "objc/objc-sync.h", "objc/objc.h", "objc/runtime.h"])
        // Nothing lies below the directory that the comparison would pass over for its name.
        var entries = 0
        let all = FileManager.default.enumerator(atPath: moduleHeaders.path)
        while let entry = all?.nextObject() as? String {
            var isDirectory: ObjCBool = false
            if FileManager.default.fileExists(atPath: moduleHeaders.appendingPathComponent(entry).path, isDirectory: &isDirectory), !isDirectory.boolValue { entries += 1 }
        }
        XCTAssertEqual(entries, headers.count)
    }

    func testNoHeaderOfTheModuleRepeatsAPassageOfObjc4() throws {
        let objc4 = try objc4()
        let headers = try sources(below: moduleHeaders)
        XCTAssertFalse(headers.isEmpty)
        for header in headers {
            let read = ReadSource(header.bytes)
            XCTAssertFalse(read.code.isEmpty, header.name)
            XCTAssertFalse(read.comments.isEmpty, header.name)
            XCTAssertEqual(objc4.passages.repeated(by: read, named: header.name, known: knownRuns(of: header.name)), [], header.name)
        }
    }

    /// Every known run is in its header once, holds no preprocessor directive, is three lines or
    /// more, and is shared with objc4 from its first line to its last: the list excuses nothing
    /// that is not there, and without the list each run is found.
    func testEveryKnownSharedRunIsInItsHeaderAndInObjc4() throws {
        let objc4 = try objc4()
        let headers = try sources(below: moduleHeaders)
        XCTAssertEqual(knownShared.keys.sorted(), ["ObjectiveC.modulemap", "objc/objc-sync.h", "objc/objc.h", "objc/runtime.h"])
        for (name, texts) in knownShared {
            let header = try XCTUnwrap(headers.first { $0.name == name }, name)
            let read = ReadSource(header.bytes)
            let runs = knownRuns(of: name)
            XCTAssertEqual(runs.count, texts.count, name)
            XCTAssertEqual(Passages.places(of: runs, in: read.code.map(\.text)).count, runs.count, name)
            var windows = 0
            for run in runs {
                XCTAssertGreaterThanOrEqual(run.count, passageLines, name)
                XCTAssertFalse(run.contains { $0.hasPrefix("#") }, "\(name): \(run)")
                for start in 0 ... run.count - passageLines {
                    XCTAssertNotNil(objc4.passages.code[run[start ..< start + passageLines].joined(separator: "\n")], "\(name): \(run[start...].prefix(passageLines))")
                }
                windows += run.count - passageLines + 1
            }
            let unexcused = objc4.passages.repeated(by: read, named: name)
            XCTAssertEqual(unexcused.count, windows, "\(name): \(unexcused)")
            XCTAssertTrue(unexcused.allSatisfy { $0.contains("three lines of code") }, "\(name): \(unexcused)")
        }
    }

    /// A known run excuses the lines inside it and no line beside it: the run of objc.h followed
    /// by the line that follows it in objc4 is a passage of three lines, on the run's last lines.
    func testAKnownSharedRunExcusesNothingBesideIt() throws {
        let objc4 = try objc4()
        let run = try XCTUnwrap(knownRuns(of: "objc/objc.h").first)
        let file = try XCTUnwrap(objc4.files.first { $0.name == "runtime/objc.h" })
        let lines = ReadSource(file.bytes).code.map(\.text)
        let place = try XCTUnwrap(Passages.places(of: [run], in: lines).first)
        XCTAssertLessThan(place.upperBound, lines.count)
        let longer = (run + [lines[place.upperBound]]).joined(separator: "\n") + "\n"
        XCTAssertEqual(objc4.passages.repeated(by: ReadSource(Array(longer.utf8)), named: "objc.h", known: [run]),
                       ["objc.h:\(run.count - 1): three lines of code that are also in ThirdParty/objc4/runtime/objc.h"])
        let before = ([lines[place.lowerBound - 1]] + run).joined(separator: "\n") + "\n"
        XCTAssertEqual(objc4.passages.repeated(by: ReadSource(Array(before.utf8)), named: "objc.h", known: [run]),
                       ["objc.h:1: three lines of code that are also in ThirdParty/objc4/runtime/objc.h"])
        let alone = run.joined(separator: "\n") + "\n"
        XCTAssertEqual(objc4.passages.repeated(by: ReadSource(Array(alone.utf8)), named: "objc.h", known: [run]), [])
        XCTAssertEqual(objc4.passages.repeated(by: ReadSource(Array(alone.utf8)), named: "objc.h").count, run.count - passageLines + 1)
    }

    /// The four constructs that are written from their documentation pages (ADR-0032:
    /// OBJC_EXTERN, OBJC_ENUM and OBJC_OPTIONS, objc_AssociationPolicy, objc_super) share with
    /// objc4 the single lines listed here and no other: a line of one of them that becomes a
    /// line of objc4 again, in any of its files, is found, and so is a listed line that is
    /// no longer shared or no longer there.
    func testTheConstructsWrittenFromTheirPagesShareOnlyTheListedLinesWithObjc4() throws {
        let objc4 = try objc4()
        var lines = Set<String>()
        for file in objc4.files { lines.formUnion(ReadSource(file.bytes).code.map(\.text)) }
        XCTAssertGreaterThan(lines.count, 10000)
        let headers = try sources(below: moduleHeaders)
        let constructs: [(header: String, count: Int, belongs: (String) -> Bool, shared: [String])] = [
            ("objc/objc-api.h", 8, { $0.hasPrefix("#defineOBJC_EXTERN") || $0.hasPrefix("#defineOBJC_ENUM(") || $0.hasPrefix("#defineOBJC_OPTIONS(") },
             ["#defineOBJC_EXTERNextern\"C\"", "#defineOBJC_EXTERNextern"]),
            ("objc/runtime.h", 7, { !$0.hasPrefix("OBJC_EXPORT") && ($0.contains("objc_AssociationPolicy") || $0.hasPrefix("OBJC_ASSOCIATION_")) },
             ["OBJC_ASSOCIATION_ASSIGN=0,", "OBJC_ASSOCIATION_COPY_NONATOMIC=3,"]),
            ("objc/message.h", 3, { $0 == "structobjc_super{" || $0.hasSuffix("receiver;") || $0.hasSuffix("super_class;") },
             ["structobjc_super{"]),
        ]
        for construct in constructs {
            let header = try XCTUnwrap(headers.first { $0.name == construct.header }, construct.header)
            let own = ReadSource(header.bytes).code.map(\.text).filter(construct.belongs)
            XCTAssertEqual(own.count, construct.count, "\(construct.header): \(own)")
            XCTAssertEqual(own.filter { lines.contains($0) }, construct.shared, construct.header)
        }
        // The lines of objc4 for the same constructs, read in its own headers by the same rule, are all found.
        for (construct, namesake) in zip(constructs, ["runtime/objc-api.h", "runtime/runtime.h", "runtime/message.h"]) {
            let file = try XCTUnwrap(objc4.files.first { $0.name == namesake }, namesake)
            let theirs = ReadSource(file.bytes).code.map(\.text).filter(construct.belongs)
            XCTAssertGreaterThanOrEqual(theirs.count, 3, "\(namesake): \(theirs)")
            XCTAssertEqual(theirs.filter { lines.contains($0) }, theirs, namesake)
            XCTAssertGreaterThan(Set(theirs).subtracting(construct.shared).count, 0, namesake)
        }
    }

    /// Every header of the module is Nashi's own file under Apache-2.0 and names no other license.
    func testEveryHeaderOfTheModuleIsUnderApache() throws {
        for header in try sources(below: moduleHeaders) {
            let text = String(decoding: header.bytes, as: UTF8.self)
            XCTAssertTrue(text.hasPrefix("// SPDX-License-Identifier: Apache-2.0\n"), header.name)
            for foreign in ["APPLE_LICENSE", "Apple Public Source License", "APSL", "Copyright"] {
                XCTAssertFalse(text.contains(foreign), "\(header.name) names \(foreign)")
            }
        }
    }

    // MARK: The comparison finds what it is for

    /// The namesakes of objc4, read as if they were headers of the module, are full of passages.
    func testAHeaderOfObjc4IsFoundToRepeatObjc4() throws {
        let objc4 = try objc4()
        for name in Self.namesakes {
            let file = try XCTUnwrap(objc4.files.first { $0.name == name }, name)
            let found = objc4.passages.repeated(by: ReadSource(file.bytes), named: name)
            XCTAssertTrue(found.contains { $0.contains("three lines of code") }, "\(name): \(found.prefix(3))")
            XCTAssertTrue(found.contains { $0.contains("comment") }, "\(name): \(found.prefix(3))")
        }
    }

    /// One passage of objc4 put into a header of the module is found there, on its line, and
    /// the header without it is not: three lines with a directive, three lines without one, a
    /// run of twenty lines without one, a whole comment, and six words of a comment inside
    /// another sentence. The known runs of the header excuse none of them.
    func testOnePassagePutIntoAHeaderOfTheModuleIsFound() throws {
        let objc4 = try objc4()
        let header = try XCTUnwrap(try sources(below: moduleHeaders).first { $0.name == "objc/objc.h" })
        let own = String(decoding: header.bytes, as: UTF8.self)
        let ownLines = own.split(separator: "\n", omittingEmptySubsequences: false).count
        let known = knownRuns(of: "objc/objc.h")
        XCTAssertEqual(objc4.passages.repeated(by: ReadSource(header.bytes), named: "objc.h", known: known), [])

        for name in ["runtime/objc.h", "runtime/message.h", "runtime/objc-api.h"] {
            let file = try XCTUnwrap(objc4.files.first { $0.name == name }, name)
            let read = ReadSource(file.bytes)

            // Code: the first three lines in a row of which one is a directive and the first
            // three of which none is, written out with other white space and with comments of
            // the module's own between them.
            for directive in [true, false] {
                let start = try XCTUnwrap((0 ... read.code.count - passageLines).first { first in
                    read.code[first ..< first + passageLines].contains { $0.text.hasPrefix("#") } == directive
                }, "\(name): \(directive)")
                let taken = read.code[start ..< start + passageLines].map(\.text)
                let pasted = own + "\n" + taken.map { "  " + $0.replacingOccurrences(of: "#", with: "#  ") + "  // a remark of one's own\n\n" }.joined()
                expectOne(objc4.passages.repeated(by: ReadSource(Array(pasted.utf8)), named: "objc.h", known: known),
                          "objc.h:\(ownLines + 1): three lines of code that are also in ThirdParty/objc4/", "\(name): \(taken)")
                // Two of the three are not a passage.
                let two = own + "\n" + taken.dropLast().map { $0 + "\n" }.joined() + "int nashi_own_declaration;\n"
                XCTAssertEqual(objc4.passages.repeated(by: ReadSource(Array(two.utf8)), named: "objc.h", known: known), [], "\(name): \(taken)")
            }

            // Comments: one with six words or more, none of which reads as code.
            let comment = try XCTUnwrap(read.comments.first { $0.words.count >= phraseWords + 2 && $0.words.allSatisfy { $0.utf8.allSatisfy { $0 < 0x80 } } }, name)
            let whole = own + "\n/* " + comment.words.joined(separator: ",  ").uppercased() + " */\n"
            expectOne(objc4.passages.repeated(by: ReadSource(Array(whole.utf8)), named: "objc.h", known: known),
                      "objc.h:\(ownLines + 1): a comment that is also a comment of ThirdParty/objc4/", "\(name): \(comment.words)")
            // Six of its words, inside a sentence of the module's own that runs over two lines.
            let inside = own + "\n// nashi begins a sentence and " + comment.words[1 ... 3].joined(separator: " ") + "\n// "
                + comment.words[4 ... phraseWords].joined(separator: " ") + " is how nashi ends it\n"
            expectOne(objc4.passages.repeated(by: ReadSource(Array(inside.utf8)), named: "objc.h", known: known),
                      "objc.h:\(ownLines + 1): six words of a comment that are also in a comment of ThirdParty/objc4/", "\(name): \(comment.words)")
            let five = own + "\n// nashi begins a sentence and " + comment.words[1 ... 3].joined(separator: " ") + "\n// "
                + comment.words[4 ..< phraseWords].joined(separator: " ") + " nashi is how nashi ends it\n"
            XCTAssertEqual(objc4.passages.repeated(by: ReadSource(Array(five.utf8)), named: "objc.h", known: known), [], "\(name): \(comment.words)")
        }
    }

    /// Twenty lines in a row without a preprocessor directive, taken from each namesake that
    /// has such a run and put behind a header of the module, are found from the first of them
    /// to the last.
    func testALongRunWithoutADirectiveIsFound() throws {
        let objc4 = try objc4()
        let header = try XCTUnwrap(try sources(below: moduleHeaders).first { $0.name == "objc/objc.h" })
        let own = String(decoding: header.bytes, as: UTF8.self)
        let ownLines = own.split(separator: "\n", omittingEmptySubsequences: false).count
        let length = 20
        var tried = 0
        for name in Self.namesakes {
            let file = try XCTUnwrap(objc4.files.first { $0.name == name }, name)
            let lines = ReadSource(file.bytes).code.map(\.text)
            guard lines.count >= length, let start = (0 ... lines.count - length).first(where: { first in
                !lines[first ..< first + length].contains { $0.hasPrefix("#") }
            }) else { continue }
            tried += 1
            let pasted = own + "\n" + lines[start ..< start + length].map { $0 + "\n" }.joined()
            let found = objc4.passages.repeated(by: ReadSource(Array(pasted.utf8)), named: "objc.h", known: knownRuns(of: "objc/objc.h"))
            XCTAssertEqual(found.count, length - passageLines + 1, "\(name): \(found)")
            for (index, line) in found.enumerated() {
                XCTAssertTrue(line.hasPrefix("objc.h:\(ownLines + 1 + index): three lines of code that are also in ThirdParty/objc4/"), "\(name): \(line)")
            }
        }
        XCTAssertGreaterThanOrEqual(tried, 3)
    }

    private func expectOne(_ found: [String], _ prefix: String, _ what: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(found.count, 1, "\(what): \(found)", file: file, line: line)
        XCTAssertTrue(found.first?.hasPrefix(prefix) ?? false, "\(what): \(found)", file: file, line: line)
    }

    /// A comment that stands inside a parameter list is read as a comment, and the code around
    /// it as code without it.
    func testACommentInsideADeclarationIsReadApartFromIt() {
        let read = ReadSource(Array("void f(void /* first, second */);  // third\nchar *s = \"// no /* comment */\"; /* fourth\nfifth */ int x;\n#endif\n}\n".utf8))
        XCTAssertEqual(read.code.map(\.text), ["voidf(void);", "char*s=\"// no /* comment */\";", "intx;"])
        XCTAssertEqual(read.code.map(\.line), [1, 2, 3])
        XCTAssertEqual(read.comments.map(\.words), [["first", "second"], ["third"], ["fourth", "fifth"]])
        XCTAssertEqual(read.comments.map(\.line), [1, 1, 2])
        let lines = ReadSource(Array("// One two\n// three.\nint x; // four\n\n// five\n".utf8))
        XCTAssertEqual(lines.comments.map(\.words), [["one", "two"], ["three."], ["one", "two", "three."], ["four"], ["five"]])
    }
}
