// SPDX-License-Identifier: Apache-2.0
// jpeg-flow <probe.swift>: which records of a probe hold pixels read after decoding a JPEG and
// nothing else (tools/jpeg-flow/README.md).
import Foundation
import SwiftParser
import SwiftSyntax

func stop(_ message: String, _ status: Int32) -> Never {
    FileHandle.standardError.write(Data("jpeg-flow: \(message)\n".utf8))
    exit(status)
}

let arguments = Array(CommandLine.arguments.dropFirst())
guard arguments.count == 1 else { stop("usage: jpeg-flow <file.swift>", 2) }
let path = arguments[0]
guard (try? FileManager.default.attributesOfItem(atPath: path))?[.type] as? FileAttributeType == .typeRegular else {
    stop("\(path): not a regular file", 1)
}
guard let data = FileManager.default.contents(atPath: path), let source = String(data: data, encoding: .utf8) else {
    stop("\(path): cannot be read as UTF-8", 1)
}
let file = Parser.parse(source: source)
guard !file.hasError else { stop("\(path): the parser reports syntax errors", 1) }

let interpreter = Interpreter()
interpreter.run(file)

let records = interpreter.records.map { record -> [String: Any] in
    ["key": record.key.map { $0 as Any? ?? NSNull() }, "jpeg": record.flags.subtracting(.blank) == .jpeg,
     "empty": record.flags.isEmpty]
}
let report: [String: Any] = ["format": 1, "records": records]
let output = try JSONSerialization.data(withJSONObject: report, options: [.sortedKeys])
FileHandle.standardOutput.write(output)
FileHandle.standardOutput.write(Data("\n".utf8))
