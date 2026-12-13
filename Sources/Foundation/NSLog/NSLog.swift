// SPDX-License-Identifier: Apache-2.0
// The area Foundation/NSLog (docs/spec/Foundation/NSLog.md).
// https://developer.apple.com/documentation/foundation/nslog(_:_:)
// https://developer.apple.com/documentation/foundation/nslogv(_:_:)

internal import NashiRuntime

public func NSLog(_ format: String, _ args: any CVarArg...) {
    nashiUnimplemented("NSLog(_:_:)")
}

public func NSLogv(_ format: String, _ args: CVaListPointer) {
    nashiUnimplemented("NSLogv(_:_:)")
}
