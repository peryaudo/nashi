// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// What lets `catch` name the code of a bridged error. Adapted from swiftlang/swift, tag
// swift-5.4-RELEASE, `stdlib/public/Darwin/Foundation/NSError.swift`: the protocols
// `_BridgedStoredNSError` and `_ErrorCodeProtocol` and the pattern-matching operator. Changed by
// Nashi: the first protocol keeps only the code, the one member the operator reads, and the
// second names its error type as a primary associated type, so a conformance states it where
// it is inherited.

public protocol _BridgedStoredNSError: Error {
    associatedtype Code: _ErrorCodeProtocol
    var code: Code { get }
}

public protocol _ErrorCodeProtocol<_ErrorType>: Equatable {
    associatedtype _ErrorType: _BridgedStoredNSError where _ErrorType.Code == Self
}

extension _ErrorCodeProtocol {
    /// Allow one to match an error code against an arbitrary error.
    public static func ~= (match: Self, error: any Error) -> Bool {
        guard let specificError = error as? Self._ErrorType else { return false }

        return match == specificError.code
    }
}
