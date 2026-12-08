// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftDeclsCore

do {
    print(try run(Array(CommandLine.arguments.dropFirst())))
} catch let failure as Failure {
    FileHandle.standardError.write(Data(("swift-decls: " + failure.message + "\n").utf8))
    exit(failure.message.hasPrefix("usage:") ? 2 : 1)
} catch {
    FileHandle.standardError.write(Data("swift-decls: \(error)\n".utf8))
    exit(1)
}
