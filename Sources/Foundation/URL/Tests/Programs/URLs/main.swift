// SPDX-License-Identifier: Apache-2.0
// The program URLs: the rules by which URL on the target differs from upstream swift-foundation
// outside Apple's framework build (ThirdParty/swift-foundation/README.md, `url-oracle-behavior`;
// ADR-0090),
// one or more checks for each, on input text of its own. Every expected value follows from the
// rule the memo docs/spec/Foundation/URL.md states in the group named beside it (O-A to O-I,
// N-A to N-I), or from the Unicode data of the standard library in the same process. It prints
// one line for every check that fails and, last, the number of checks made, which the test
// states.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what)")
    }
}

/// Compares the text of two values scalar by scalar; `==` of String is canonical equivalence,
/// which would take a composed and a decomposed letter as equal.
func same(_ a: String?, _ b: String?) -> Bool {
    a.map { Array($0.unicodeScalars) } == b.map { Array($0.unicodeScalars) }
}

func url(_ text: String, _ base: String? = nil) -> URL {
    URL(string: text, relativeTo: base.flatMap { URL(string: $0) })!
}

// O-D, N-D: the hash takes the relative string alone; equality still takes the base.
let onFirst = url("x/y", "http://h1.example/p/")
let onSecond = url("x/y", "http://h2.example/q/r")
let onNone = url("x/y")
check(onFirst != onSecond && onFirst.hashValue == onSecond.hashValue, "the same relative string on two bases hashes alike")
check(onFirst != onNone && onFirst.hashValue == onNone.hashValue, "a relative string with and without a base hashes alike")
check(Set([onFirst, onSecond, onNone]).count == 3, "the three are three members of a set")
check(url("?k", "http://h1.example/").hashValue == url("?k", "file:///n/").hashValue, "a query reference on two bases hashes alike")

// O-G, N-G: the user ends at the first colon of the user information.
let userInfo = url("http://ab:cd:ef@h.example/")
check(userInfo.user(percentEncoded: false) == "ab" && userInfo.user == "ab", "the user before the first colon")
check(userInfo.password(percentEncoded: false) == "cd:ef" && userInfo.password == "cd:ef", "the password after the first colon")
check(userInfo.absoluteString == "http://ab:cd:ef@h.example/", "the text is kept")

// O-F, N-F (a), (b): text before the first colon that holds no slash and is no scheme of
// RFC 3986 section 3.1 makes no relative reference either (section 4.2).
for refused in ["2ftp://h.example", "x_y:z", "q~r://h", "p q://h", "-q://h", "q%41r://h", "7:"] {
    check(URL(string: refused) == nil, "\(refused) is refused")
    check(URL(string: refused, encodingInvalidCharacters: false) == nil, "\(refused) is refused without encoding")
}
for kept in ["m+n.o-p://h.example/", "x_y/z:w", "./2ftp://h.example", "9abc", "h.example/p", "h.example:81/p", "x/y:z"] {
    check(URL(string: kept)?.relativeString == kept, "\(kept) is kept as written")
}

// O-F, N-F (c), N-F2: a component that holds a character to encode encodes the `%` of its own
// escapes too; an escape of another component is kept.
func encoded(_ text: String) -> String? {
    URL(string: text, encodingInvalidCharacters: true)?.absoluteString
}
check(encoded("http://h.example/x%41y z") == "http://h.example/x%2541y%20z", "a path escape beside a space")
check(encoded("http://h.example/?k=%41 v") == "http://h.example/?k=%2541%20v", "a query escape beside a space")
check(encoded("http://h.example/#%41 v") == "http://h.example/#%2541%20v", "a fragment escape beside a space")
check(encoded("http://u%41 v@h.example/") == "http://u%2541%20v@h.example/", "a user escape beside a space")
check(encoded("http://h.example/x%41y?k=v w") == "http://h.example/x%41y?k=v%20w", "a path escape beside a query space")
check(encoded("http://h.example/x y?k=%41") == "http://h.example/x%20y?k=%41", "a query escape beside a path space")
check(encoded("http://h.example/x%41y") == "http://h.example/x%41y", "an escape alone is kept")

// O-C, N-C: deleting the last component follows `_SwiftURL`.
for (receiver, deleted) in [("http://h.example/p/q/..", "http://h.example/p/q/../"), ("http://h.example/p/q/.", "http://h.example/p/q/"),
                            ("http://h.example/p//q.md//", "http://h.example/p/"), ("http://h.example/..", "http://h.example/../"),
                            ("http://h.example/.", "http://h.example/"), ("http://h.example/p//", "http://h.example/"),
                            ("p/..", "p/../../"), ("..", "../../"), ("file:///n/p/..", "file:///n/p/../"),
                            ("http://h.example/p/q", "http://h.example/p/")] {
    check(url(receiver).deletingLastPathComponent().absoluteString == deleted, "deleting the last component of \(receiver)")
    var mutated = url(receiver)
    mutated.deleteLastPathComponent()
    check(mutated.absoluteString == deleted, "deleteLastPathComponent of \(receiver)")
}

// O-A, N-A: an extension is percent-encoded, a direction mark too; the root gets it as a name.
for (receiver, pathExtension, appended) in [("http://h.example/p/q", "a b", "http://h.example/p/q.a%20b"),
                                            ("http://h.example/p/q", "m\u{202B}n", "http://h.example/p/q.m%E2%80%ABn"),
                                            ("http://h.example/p/q", "m\u{2068}n", "http://h.example/p/q.m%E2%81%A8n"),
                                            ("http://h.example/p/q", "a b.c", "http://h.example/p/q.a%20b.c"),
                                            ("http://h.example/", "md", "http://h.example/.md"),
                                            ("http://h.example//", "md", "http://h.example/.md/"),
                                            ("file:///", "md", "file:///.md"),
                                            ("http://h.example/p/q", "c.d/e", "http://h.example/p/q"),
                                            ("file:///n/q", "\u{E8}", "file:///n/q.e%CC%80")] {
    check(url(receiver).appendingPathExtension(pathExtension).absoluteString == appended, "the extension \(pathExtension) of \(receiver)")
    var mutated = url(receiver)
    mutated.appendPathExtension(pathExtension)
    check(mutated.absoluteString == appended, "appendPathExtension \(pathExtension) of \(receiver)")
}
check(URL(filePath: "/n/q").appendingPathExtension("a\u{200F}b").absoluteString == "file:///n/q.a%E2%80%8Fb", "a mark on a file path")

// O-B, N-B: a not-directory hint keeps the slashes of the appended text as given.
let folderless = url("http://h.example/p")
check(folderless.appending(path: "r/", directoryHint: .notDirectory).absoluteString == "http://h.example/p/r/", "one slash kept")
check(folderless.appending(path: "r//", directoryHint: .notDirectory).absoluteString == "http://h.example/p/r//", "two slashes kept")
check(folderless.appendingPathComponent("r/", isDirectory: false).absoluteString == "http://h.example/p/r/", "isDirectory false keeps the slash")
check(URL(filePath: "/n/p").appending(path: "r/", directoryHint: .notDirectory).absoluteString == "file:///n/p/r/", "kept on a file URL")
check(folderless.appending(path: "r", directoryHint: .notDirectory).absoluteString == "http://h.example/p/r", "no slash added")
check(folderless.appending(path: "r", directoryHint: .isDirectory).absoluteString == "http://h.example/p/r/", "a directory gets one")
check(folderless.appending(component: "r/", directoryHint: .notDirectory).absoluteString == "http://h.example/p/r%2F", "a component encodes its slash")
var appendedInPlace = folderless
appendedInPlace.append(path: "r//", directoryHint: .notDirectory)
check(appendedInPlace.absoluteString == "http://h.example/p/r//", "append keeps the slashes")
appendedInPlace = folderless
appendedInPlace.appendPathComponent("r/", isDirectory: false)
check(appendedInPlace.absoluteString == "http://h.example/p/r/", "appendPathComponent keeps the slash")

// O-I, N-I, N-I2: standardizing runs remove_dot_segments of RFC 3986 section 5.2.4 on the
// receiver's own path text, keeps the base and writes no `/.` before a leading `//`.
for (receiver, standardized) in [("x/../y", "/y"), ("../x/./y", "x/y"), ("x/y/../../../z", "/z"), ("..", ""), (".", ""),
                                 ("./x", "x"), ("x/..", "/"), ("x/..//y", "//y"), ("/x/..//y", "//y"),
                                 ("http://h.example/../../z", "http://h.example/z"), ("file:/n/x/../y", "file:///n/y"),
                                 ("file:/x/..//y", "file:////y"), ("q://", "q:///"), ("mailto:x/../y", "mailto:x/../y"),
                                 ("http://h.example/x/./y/../z?k#f", "http://h.example/x/z?k#f")] {
    check(url(receiver).standardized.relativeString == standardized, "standardized \(receiver)")
    var mutated = url(receiver)
    mutated.standardize()
    check(mutated.relativeString == standardized, "standardize \(receiver)")
}
let standardizedOnBase = url("w/../v", "http://h.example/p/q").standardized
check(standardizedOnBase.relativeString == "/v" && standardizedOnBase.absoluteString == "http://h.example/v", "a relative string on a base")
check(standardizedOnBase.baseURL?.absoluteString == "http://h.example/p/q", "the base is kept")
let climbingOnBase = url("../../v", "http://h.example/p/q/r").standardized
check(climbingOnBase.relativeString == "v" && climbingOnBase.absoluteString == "http://h.example/p/q/v", "leading .. dropped")
let queryOnBase = url("?k", "http://h.example/p/../q").standardized
check(queryOnBase.absoluteString == "http://h.example/p/../q?k", "an empty path keeps its base as it is")

// O-H, N-H, N-H2: decoded path text that is not UTF-8 reads as empty.
let undecodable = url("http://h.example/x%FEy")
check(undecodable.path == "" && undecodable.relativePath == "" && undecodable.path(percentEncoded: false) == "", "the path is empty")
check(undecodable.lastPathComponent == "" && undecodable.pathComponents == ["/", ""], "its component is empty")
check(url("http://h.example/x%FEy.md").pathExtension == "", "its extension is empty")
let earlier = url("http://h.example/x%FEy/c.md")
check(earlier.lastPathComponent == "c.md" && earlier.pathExtension == "" && earlier.path == "", "an earlier component empties the text")
check(url("http://h.example/ok/x%FEy").pathComponents == ["/", "ok", ""], "a later component")
check(url("http://h.example/x%FEy/ok").pathComponents == ["/", "", "ok"], "an earlier component")
let underUndecodable = url("c", "http://h.example/x%FEy/")
check(underUndecodable.path == "" && underUndecodable.relativePath == "c", "a reference on such a base")
check(undecodable.path(percentEncoded: true) == "/x%FEy", "the encoded path is kept")
check(url("http://h.example/x%C3%A9y").path == "/x\u{E9}y", "UTF-8 escapes decode")

// O-E, N-E (d): a file system representation repairs ill-formed UTF-8 with one U+FFFD for each
// ill-formed byte and one for a truncated sequence.
func fromFileSystem(_ bytes: [UInt8]) -> String {
    (bytes + [0]).withUnsafeBufferPointer {
        $0.withMemoryRebound(to: CChar.self) {
            URL(fileURLWithFileSystemRepresentation: $0.baseAddress!, isDirectory: false, relativeTo: nil).absoluteString
        }
    }
}
check(fromFileSystem(Array("/n/x".utf8) + [0xFE] + Array("y".utf8)) == "file:///n/x%EF%BF%BDy", "one ill-formed byte")
check(fromFileSystem(Array("/n/".utf8) + [0xC0, 0xFE] + Array("y".utf8)) == "file:///n/%EF%BF%BD%EF%BF%BDy", "two ill-formed bytes")
check(fromFileSystem(Array("/n/".utf8) + [0xF0, 0x9F, 0x98] + Array("y".utf8)) == "file:///n/%EF%BF%BDy", "a truncated sequence")
check(fromFileSystem(Array("/n/\u{F1}".utf8)) == "file:///n/%C3%B1", "valid bytes are not decomposed")

// O-E, N-E (a), (b): the text of a file URL is decomposed, with the HFS Plus ranges kept.
func filePath(_ name: String) -> String {
    URL(filePath: "/n/" + name, directoryHint: .notDirectory).absoluteString
}
check(filePath("\u{F1}") == "file:///n/n%CC%83", "a composed letter is decomposed")
check(filePath("n\u{303}") == "file:///n/n%CC%83", "a decomposed letter is kept")
check(filePath("\u{AC01}") == "file:///n/%E1%84%80%E1%85%A1%E1%86%A8", "a Hangul syllable into its jamo")
check(filePath("\u{2126}") == "file:///n/%E2%84%A6", "U+2126 of U+2000 to U+2FFF is kept")
check(filePath("\u{F900}") == "file:///n/%EF%A4%80", "U+F900 of U+F900 to U+FAFF is kept")
check(filePath("\u{2F800}") == "file:///n/%F0%AF%A0%80", "U+2F800 of U+2F800 to U+2FAFF is kept")
check(filePath("\u{FB01}") == "file:///n/%EF%AC%81", "a compatibility ligature is kept")
check(URL(fileURLWithPath: "/n/\u{F1}", isDirectory: false).absoluteString == "file:///n/n%CC%83", "fileURLWithPath decomposes")
check(URL(filePath: "/n").appending(path: "\u{F1}").absoluteString == "file:///n/n%CC%83", "appending to a file URL decomposes")
check(url("http://h.example/n").appending(path: "\u{F1}").absoluteString == "http://h.example/n/%C3%B1", "appending to http does not")
let composedFile = url("file:///n/%C3%B1")
check(same(composedFile.path, "/n/\u{F1}") && same(composedFile.lastPathComponent, "\u{F1}"), "reading keeps the composed text")
check(same(composedFile.withUnsafeFileSystemRepresentation { $0.map { String(cString: $0) } }, "/n/n\u{303}"),
      "the file system representation is decomposed")
check(url("file:///n/x%FEy").withUnsafeFileSystemRepresentation { $0.map { String(cString: $0) } } == "",
      "an undecodable file system representation is empty")
check(url("file:///n/a%2Fb").withUnsafeFileSystemRepresentation { $0.map { String(cString: $0) } } == "/n/a%2Fb",
      "an escaped slash stays escaped")

// decomposedStringWithCanonicalMapping: the standard library's canonical decomposition of a
// decomposable scalar, with combining marks in canonical order; other text is kept.
check(same("\u{E9}".decomposedStringWithCanonicalMapping, "e\u{301}"), "a composed letter")
check(same("\u{212B}".decomposedStringWithCanonicalMapping, "A\u{30A}"), "the angstrom sign")
check(same("a\u{301}\u{323}".decomposedStringWithCanonicalMapping, "a\u{323}\u{301}"), "marks in canonical order")
check(same("\u{1E0B}\u{323}".decomposedStringWithCanonicalMapping, "d\u{323}\u{307}"), "a decomposition reordered with a mark")
check(same("a\u{301}\u{302}".decomposedStringWithCanonicalMapping, "a\u{301}\u{302}"), "marks of one class keep their order")
check(same("\u{FB01}x\u{1F600}".decomposedStringWithCanonicalMapping, "\u{FB01}x\u{1F600}"), "other text is kept")
check(same("\u{D55C}".decomposedStringWithCanonicalMapping, "\u{1112}\u{1161}\u{11AB}"), "a Hangul syllable")
check(same(Substring("x\u{C5}y").decomposedStringWithCanonicalMapping, "xA\u{30A}y"), "a substring")
check("".decomposedStringWithCanonicalMapping.isEmpty, "the empty string")

// NSURL.md B1, B2, B4, B12 and NSCoding.md R9.
final class DerivedURL: NSURL, @unchecked Sendable {}
let derived = DerivedURL(string: "photo.jpg", relativeTo: onFirst.baseURL)!
check((derived as URL) as NSURL === derived, "bridging preserves a subclass instance")
check((onFirst as NSURL) === (onFirst as NSURL), "one value shares a reference")
let spaced = URL(filePath: "/folder name/entry")
check(spaced.dataRepresentation != (spaced as NSURL).dataRepresentation, "file bridge byte representations differ")
check(spaced.dataRepresentation == Data("file:///folder name/entry".utf8), "URL bytes keep the space")
check((spaced as NSURL).dataRepresentation == Data("file:///folder%20name/entry".utf8),
      "NSURL bytes encode the space")
let archived = try NSKeyedArchiver.archivedData(withRootObject: onFirst, requiringSecureCoding: true)
let restored = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSURL.self, from: archived)
check(restored?.relativeString == onFirst.relativeString, "archiving keeps the relative text")
check(restored?.baseURL == onFirst.baseURL, "archiving keeps the base")
check(restored?.absoluteString == onFirst.absoluteString, "archiving keeps the resolved text")

// NSURL.md B12, P8, N11. Exercise the inherited required initializer directly.
let writer = NSKeyedArchiver(requiringSecureCoding: true)
let withPort = DerivedURL(string: "image", relativeTo: url("https://host.example:8123/assets/"))!
withPort.encode(with: writer)
let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
let decoded = DerivedURL(coder: reader)!
reader.finishDecoding()
check(decoded.relativeString == withPort.relativeString && decoded.baseURL == withPort.baseURL,
      "the inherited coder initializer restores the relative URL and its base")
check(decoded.port?.intValue == 8123 && decoded.port === decoded.port, "the decoded URL retains its inherited port")
check((decoded as URL) as NSURL === decoded, "bridging preserves the decoded subclass instance")

// NSURL.md N12. A malformed authority in data still belongs to its own scheme.
let malformed = "https://files.example:bad:80/folder?q=1"
let bytes = Data(malformed.utf8)
let fromBytes = NSURL(dataRepresentation: bytes, relativeTo: onFirst.baseURL)
check(fromBytes.relativeString == malformed, "malformed authority keeps its text")
check(fromBytes.absoluteString == malformed, "malformed absolute URL ignores the base")
check(fromBytes.dataRepresentation == bytes, "malformed authority keeps its bytes")
check(fromBytes.port == nil, "a nonnumeric port is absent")
let networkPath = Data("//[invalid/path".utf8)
let resolved = NSURL.absoluteURL(withDataRepresentation: networkPath, relativeTo: onFirst.baseURL)
check(resolved.absoluteString == "http://[invalid/path", "a network path in data inherits the scheme")

// NSURL.md G2-G3. An escaped percent sign does not introduce another escape.
let literal = NSURL(fileURLWithPath: "/folder/%00", isDirectory: false)
check(String(cString: literal.fileSystemRepresentation) == "/folder/%00", "literal percent followed by zeros")
var sentinel: CChar = 99
check(!literal.getFileSystemRepresentation(&sentinel, maxLength: -1) && sentinel == 99, "negative capacity writes nothing")

// NSURL.md Q4.
let text = "https://host.example/entry?tag=one%20two"
let address = NSURL(string: text)!
check(!address.isEqual(NSDate(timeIntervalSince1970: 0)), "a URL is unequal to a date")

// NSURL.md S6 and swift-foundation URLComponents_ObjC.swift.
var parts = URLComponents(string: text)!
let reference: URLComponents.ReferenceType = parts as NSURLComponents
check(!address.isEqual(reference), "a URL is unequal to its components")
check(!reference.isEqual(address), "components are unequal to the URL")
let copied = reference.copy() as! NSURLComponents
check(copied !== reference && copied.isEqual(reference) && copied.hash == reference.hash,
      "components copy has independent identity and equal contents")
parts.path = "/other"
check((reference as URLComponents).string == text, "components bridge keeps a snapshot")

print("checks: \(checks)")
