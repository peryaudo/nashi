// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014-2016, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Formatter.Context, what a formatter's text is capitalized for. Adapted from
// swiftlang/swift-corelibs-foundation, tag swift-6.4.3-RELEASE: the enumeration `Context` and its
// six cases in `Sources/Foundation/Formatter.swift`. Changed by Nashi: the enumeration is the C
// type iOS declares, whose cases NashiFormatterTypes.h of ThirdParty/swift-foundation has with the
// raw values the oracle recorded; here it gets its Swift name.

import _NashiFormatterTypes

extension Formatter {
    public typealias Context = __NSFormattingContext
}
