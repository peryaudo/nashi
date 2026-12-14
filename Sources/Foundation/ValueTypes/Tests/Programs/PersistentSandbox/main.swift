// SPDX-License-Identifier: Apache-2.0

import Foundation

let manager = FileManager.default
let home = NSHomeDirectory()
let documents = try manager.url(for: .documentDirectory, in: .userDomainMask,
                                appropriateFor: nil, create: false)
let library = try manager.url(for: .libraryDirectory, in: .userDomainMask,
                              appropriateFor: nil, create: false)
let document = documents.appendingPathComponent("saved.txt")
let preference = library.appendingPathComponent("Preferences/saved.txt")

switch CommandLine.arguments[1] {
case "write":
    try Data("saved document".utf8).write(to: document)
    try Data("saved preference".utf8).write(to: preference)
case "read":
    let documentContents = try Data(contentsOf: document)
    let preferenceContents = try Data(contentsOf: preference)
    precondition(documentContents == Data("saved document".utf8))
    precondition(preferenceContents == Data("saved preference".utf8))
case "empty":
    precondition(!manager.fileExists(atPath: document.path))
    precondition(!manager.fileExists(atPath: preference.path))
default:
    fatalError("Expected write, read or empty")
}
print(home)
