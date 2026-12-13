// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nstemporarydirectory()
// Share FileManager's path before URL conversion (swift-foundation, String+Path.swift).
public func NSTemporaryDirectory() -> String {
    String.temporaryDirectoryPath
}
