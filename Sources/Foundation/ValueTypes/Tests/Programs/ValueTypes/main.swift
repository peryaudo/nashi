// SPDX-License-Identifier: Apache-2.0
// The program ValueTypes: the value types of Foundation, which are swift-foundation built for
// the target, beside the classes of the Objective-C layer, in one file and through the one
// `import Foundation`. It prints one line for every check that fails and, last, the number of
// checks made, which the test states. Every expected value below follows from the documented
// meaning of the call (a Unix time, RFC 3339, RFC 4648, ISO 8601) or is compared with what the
// C library answers in the same process.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what)")
    }
}

/// A value the optimizer cannot see through.
@inline(never)
func opaque<T>(_ value: T) -> T {
    value
}

/// A class of the Objective-C layer, written in Swift, that keeps value types.
final class Record: NSObject {
    var stamp = Date(timeIntervalSince1970: 0)
    var payload = Data()
    var link: URL?
}

struct Entry: Codable, Equatable {
    var number: Int
    var link: URL
    var payload: Data
    var stamp: Date
}

// The source is compiled as for iOS, and the modules are there.
#if os(iOS) && canImport(Foundation) && canImport(FoundationEssentials) && !os(Linux)
check(true, "the conditions of the target")
#else
check(false, "the conditions of the target")
#endif

// Data, and a file that reports the size 0 on Linux and still has content.
let bytes = Data(opaque([0x4e, 0x61, 0x73, 0x68, 0x69] as [UInt8]))
check(bytes.count == 5 && bytes[1] == 0x61, "Data from bytes")
check(bytes.base64EncodedString() == "TmFzaGk=", "base64 of five bytes")
check(Data(base64Encoded: "TmFzaGk=") == bytes, "base64 decoded")
check(String(data: bytes, encoding: .utf8) == "Nashi", "String from Data")
check("Nashi".data(using: .utf8) == bytes, "Data from String")
let commandLine = try Data(contentsOf: URL(fileURLWithPath: "/proc/self/cmdline"))
check(commandLine.count > 0 && commandLine.last == 0, "the content of a file of /proc")

// Date and DateComponents in the Gregorian calendar and a named time zone, which needs ICU's data.
let moment = Date(timeIntervalSince1970: opaque(946_728_000))
check(moment.timeIntervalSinceReferenceDate == -31_579_200, "the reference date is 2001-01-01T00:00:00Z")
var calendar = Calendar(identifier: .gregorian)
let tokyo = TimeZone(identifier: "Asia/Tokyo")
check(tokyo != nil && tokyo?.secondsFromGMT(for: moment) == 9 * 3600, "Asia/Tokyo is nine hours ahead")
calendar.timeZone = tokyo ?? TimeZone(secondsFromGMT: 0)!
let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .weekday], from: moment)
check(parts.year == 2000 && parts.month == 1 && parts.day == 1 && parts.hour == 21 && parts.minute == 0, "2000-01-01T12:00Z in Tokyo")
check(parts.weekday == 7, "2000-01-01 was a Saturday")
check(calendar.date(from: DateComponents(year: 2000, month: 1, day: 1, hour: 21)) == moment, "a date from its components")
check(moment.formatted(Date.ISO8601FormatStyle()) == "2000-01-01T12:00:00Z", "ISO 8601 of a date")
check(TimeZone(identifier: "Nowhere/Nothing") == nil, "an unknown time zone")

// Locale and number formatting, which need ICU's data.
let german = Locale(identifier: "de_DE")
check(german.language.languageCode?.identifier == "de" && german.region?.identifier == "DE", "the parts of de_DE")
check(german.localizedString(forRegionCode: "FR") == "Frankreich", "France in German")
check(opaque(1234567.5).formatted(.number.locale(german)) == "1.234.567,5", "a number in German")
check(opaque(1234567.5).formatted(.number.locale(Locale(identifier: "en_US"))) == "1,234,567.5", "a number in English")

// URL and URLComponents.
let link = URL(string: opaque("https://example.com:8443/a%20b/c.txt?q=1#top"))
check(link?.host == "example.com" && link?.port == 8443 && link?.path == "/a b/c.txt", "the parts of a URL")
check(link?.pathExtension == "txt" && link?.lastPathComponent == "c.txt" && link?.query == "q=1" && link?.fragment == "top", "more parts of a URL")
var components = URLComponents()
components.scheme = "https"
components.host = "example.com"
components.path = "/a b"
components.queryItems = [URLQueryItem(name: "k", value: "v w")]
check(components.string == "https://example.com/a%20b?k=v%20w", "a URL from components")
check(URL(fileURLWithPath: "/tmp/x/../y.txt").standardizedFileURL.path == "/tmp/y.txt", "a standardized file URL")
if let home = getenv("CFFIXED_USER_HOME") ?? getenv("HOME") {
    check(URL.homeDirectory.path == URL(fileURLWithPath: String(cString: home), isDirectory: true).standardizedFileURL.path,
          "the home directory is the one of the environment")
} else {
    check(URL.homeDirectory.path.hasPrefix("/"), "the home directory is a path")
}

// A path string reaches the C library as written: a file whose name holds the composed letter
// U+00E9 is made, found, read and removed through the same text, and the Linux file system,
// which compares names byte for byte, holds that name and not its decomposed form.
let folder = FileManager.default.temporaryDirectory.path + "/nashi-value-types-\(getpid())"
let composed = folder + "/caf\u{E9}.txt"
let decomposed = folder + "/cafe\u{301}.txt"
check(mkdir(folder, 0o700) == 0, "a fresh folder")
check(FileManager.default.createFile(atPath: composed, contents: bytes), "a file of a composed name made")
check(access(composed, F_OK) == 0 && access(decomposed, F_OK) != 0, "the file system holds the composed name")
check(FileManager.default.fileExists(atPath: composed) && !FileManager.default.fileExists(atPath: decomposed),
      "the file of a composed name found by its name")
check(FileManager.default.contents(atPath: composed) == bytes, "the file of a composed name read")
check((try? FileManager.default.removeItem(atPath: composed)) != nil && access(composed, F_OK) != 0,
      "the file of a composed name removed")
check(rmdir(folder) == 0, "the folder removed")

// JSONEncoder and JSONDecoder over the value types.
let entry = Entry(number: 7, link: link!, payload: bytes, stamp: moment)
let encoder = JSONEncoder()
encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
encoder.dateEncodingStrategy = .secondsSince1970
let encoded = try encoder.encode(entry)
check(String(decoding: encoded, as: UTF8.self)
    == #"{"link":"https://example.com:8443/a%20b/c.txt?q=1#top","number":7,"payload":"TmFzaGk=","stamp":946728000}"#, "an encoded structure")
let decoder = JSONDecoder()
decoder.dateDecodingStrategy = .secondsSince1970
check(try decoder.decode(Entry.self, from: encoded) == entry, "a decoded structure")
check((try? decoder.decode(Entry.self, from: Data("{}".utf8))) == nil, "a structure without its keys")

// UUID, Decimal, IndexPath, ProcessInfo.
let identifier = UUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")
check(identifier?.uuidString == "E621E1F8-C36C-495A-93FC-0C247A3E6E5F" && UUID() != UUID(), "UUID")
check(Decimal(string: "0.1")! + Decimal(string: "0.2")! == Decimal(string: "0.3")!, "Decimal adds tenths exactly")
check(IndexPath(indexes: [1, 2, 3]).count == 3, "IndexPath")
var insertedPath: IndexPath = [1, 4]
insertedPath[1..<1] = [2, 3]
check(insertedPath == [1, 2, 3, 4], "an IndexPath inserts between two nodes")
var replacedPath: IndexPath = [1, 4]
replacedPath[1..<2] = [2, 3]
check(replacedPath == [1, 2, 3], "an IndexPath retains the prefix when replacing its second node")
check(ProcessInfo.processInfo.processorCount == Int(sysconf(Int32(_SC_NPROCESSORS_CONF))), "the processors of the machine")
check(ProcessInfo.processInfo.physicalMemory == UInt64(sysconf(Int32(_SC_PHYS_PAGES))) * UInt64(sysconf(Int32(_SC_PAGESIZE))), "the memory of the machine")
check(ProcessInfo.processInfo.operatingSystemVersionString != "Unknown", "the name of the system")
check(ProcessInfo.processInfo.environment["PATH"] == getenv("PATH").map { String(cString: $0) }, "the environment")

// The classes of the Objective-C layer beside them: a String a value type made, as an NSString
// and back, in an object written in Objective-C and in one written in Swift.
let absolute = opaque(link!.absoluteString)
let text = absolute as NSString
check(text.length == absolute.utf16.count && text.length == 44, "the length of an NSString made of a URL")
check(URL(string: text as String) == link, "a URL of an NSString")
let box = FVBox()
box.text = moment.formatted(Date.ISO8601FormatStyle())
check(box.textLength() == 20 && box.text == "2000-01-01T12:00:00Z", "an Objective-C object keeps what a value type formatted")
check(box.responds(to: #selector(FVBox.textLength)) && box.isKind(of: NSObject.self), "the object is of the root class")
let record = Record()
record.stamp = moment
record.payload = bytes
record.link = link
let kept: NSObject = record
check((kept as? Record)?.payload == bytes && (kept as? Record)?.stamp == moment && (kept as? Record)?.link == link, "a Swift subclass of NSObject keeps value types")
let words = opaque("a,b,c").components(separatedBy: ",") as NSArray
check(words.count == 3 && (words.object(at: 2) as? String) == "c", "an NSArray of the parts of a String")
check((words as? [String]) == ["a", "b", "c"], "and back")

print("checks: \(checks)")
