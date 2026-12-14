// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nstemporarydirectory()
public func NSTemporaryDirectory() -> String {
    SandboxPaths.temporary
}
